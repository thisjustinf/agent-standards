#!/usr/bin/env bash

# docs - oxfmt, markdownlint-cli2, lychee offline (default), path/task/ADR reference checks

# bidirectional Supersedes/Superseded-by link checks

# Offline-first; online only when STANDARDS_DOCS_ONLINE=1
# Lint is check-only unless STANDARDS_DOCS_FIX=1 (auto-fix tracked .md only)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
PAYLOAD_ROOT="$(cd "$(dirname "$SCRIPT_REAL")/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd) )"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

require_tool fd "docs discovers Markdown and ADR files with fd"
require_tool rg "docs checks task and ADR references with ripgrep"
require_tool oxfmt "docs checks Markdown formatting with oxfmt"

echo "=== docs: documentation drift checks ==="

# Format/lint tracked Markdown files only, never the whole tree.
# Passing $ROOT_DIR would process non-Markdown files such as .git/config,
# *.toml, and .github/allowed_signers.
# Check-only by default; set STANDARDS_DOCS_FIX=1 to format/lint-fix tracked .md.

md_files=()
if git -C "$ROOT_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
	while IFS= read -r f; do
		md_files+=("$f")
	done < <(git -C "$ROOT_DIR" ls-files '*.md' ':(exclude).agent-receipts/**')
fi
# Include payload Markdown under .standards/ (submodule contents are
# not listed by the consumer repo's `git ls-files`).
if [ -d "$ROOT_DIR/.standards" ]; then
	while IFS= read -r f; do
		md_files+=(".standards/${f#./}")
	done < <(cd "$ROOT_DIR/.standards" && fd --type f --extension md --hidden . . 2>/dev/null | sort)
fi
if [ "${#md_files[@]}" -eq 0 ]; then
	while IFS= read -r f; do
		md_files+=("${f#./}")
	done < <(cd "$ROOT_DIR" && fd --type f --extension md --hidden --exclude .git --exclude node_modules --exclude .agent-receipts . . 2>/dev/null | sort)
fi

if [ "${#md_files[@]}" -eq 0 ]; then
	echo "! docs: no tracked .md files found; skipping format/lint"
else
	echo "-> oxfmt on tracked .md files"
	checked_md_files=()
	for f in "${md_files[@]}"; do
		if [ "$f" = "CHANGELOG.md" ]; then
			echo "  Excluding generated CHANGELOG.md from oxfmt and markdownlint (still link-checked)"
			continue
		fi
		checked_md_files+=("$f")
	done

	if [ "${#checked_md_files[@]}" -eq 0 ]; then
		echo "oxfmt: no formatter-owned Markdown files found"
	else
		if [ "${STANDARDS_DOCS_FIX:-0}" = "1" ]; then
			echo "  STANDARDS_DOCS_FIX=1: formatting formatter-owned Markdown files"
			oxfmt_output="$(cd "$ROOT_DIR" && oxfmt --write "${checked_md_files[@]}" 2>&1)" && oxfmt_status=0 || oxfmt_status=$?
			if [ "$oxfmt_status" -ne 0 ]; then
				echo "ERROR: oxfmt failed on tracked .md files"
				trim_text "$oxfmt_output"
				exit 1
			fi
		fi
		oxfmt_output="$(cd "$ROOT_DIR" && oxfmt --check "${checked_md_files[@]}" 2>&1)" && oxfmt_status=0 || oxfmt_status=$?
		if [ "$oxfmt_status" -ne 0 ]; then
			echo "ERROR: oxfmt formatting issues detected (fail-closed;"
			echo "  fix them or run STANDARDS_DOCS_FIX=1 mise run docs)"
			trim_text "$oxfmt_output"
			exit 1
		else
			echo "oxfmt: OK"
		fi
	fi

	if ! command -v markdownlint-cli2 &>/dev/null; then
		echo "FATAL: markdownlint-cli2 not installed; cannot run docs lint (run via mise)"
		exit 1
	fi
	if [ "${#checked_md_files[@]}" -eq 0 ]; then
		echo "markdownlint-cli2: no formatter-owned Markdown files found"
	else
		echo "-> markdownlint-cli2 on tracked .md files"
		lint_args=()
		if [ "${STANDARDS_DOCS_FIX:-0}" = "1" ]; then
			lint_args+=(--fix)
			echo "  STANDARDS_DOCS_FIX=1: auto-fixing tracked .md files"
		fi
		lint_output="$(cd "$ROOT_DIR" && markdownlint-cli2 "${lint_args[@]}" "${checked_md_files[@]}" 2>&1)" && lint_status=0 || lint_status=$?
		if [ "$lint_status" -ne 0 ]; then
			echo "ERROR: markdownlint-cli2 issues detected (fail-closed;"
			echo "  fix them or run STANDARDS_DOCS_FIX=1 mise run docs)"
			trim_text "$lint_output"
			exit 1
		else
			echo "markdownlint-cli2: OK"
		fi
	fi
fi

# lychee offline link check

if command -v lychee &>/dev/null; then
	echo "-> lychee offline link check"
	if [ "${STANDARDS_DOCS_ONLINE:-0}" = "1" ]; then
		echo "  STANDARDS_DOCS_ONLINE=1: including external URLs"
	else
		echo "  STANDARDS_DOCS_ONLINE not set: offline-only mode (no external URLs)"
	fi
	lychee_output=$(lychee --offline "$ROOT_DIR" 2>&1) && lychee_status=0 || lychee_status=$?
	if [ "$lychee_status" -ne 0 ]; then
		echo "lychee: broken links found"
		trim_text "$lychee_output"
		exit 1
	fi
	if [ "${STANDARDS_DOCS_ONLINE:-0}" = "1" ]; then
		echo "lychee online: OK"
	else
		echo "lychee offline: OK"
	fi
else
	echo "FATAL: lychee not installed; cannot run offline link check (run via mise)"
	exit 1
fi

# Path and task reference checks

echo "-> Checking docs reference mise run tasks exist..."
for task in bootstrap verify verify-int arch guard docs diag up down pre-pr standards-selftest pr-contract repo-audit test agent-guard skills; do
	if ! mise run "$task" --help >/dev/null 2>&1; then
		echo "! Missing task: $task"
		exit 1
	fi
done
echo "All referenced mise tasks exist."

# ADR Supersedes/Superseded-by bidirectional link check

echo "-> Checking ADR supersession links..."
ADR_DIR="$ROOT_DIR/docs/adr"
if [ ! -d "$ADR_DIR" ]; then
	ADR_DIR="${STANDARDS_DIR}/docs/adr"
fi
if [ -d "$ADR_DIR" ]; then
	while IFS= read -r adr; do
		if rg -qi "supersedes" "$adr" 2>/dev/null; then
			target=$(rg -i "supersedes" "$adr" | head -n 1 | awk '{print $2}' | tr -d "[]")
			if [ -n "$target" ] && [ -f "$ADR_DIR/${target}.md" ]; then
				if ! rg -qi "superseded by" "$ADR_DIR/${target}.md" 2>/dev/null; then
					echo "! ADR ${target}.md missing 'Superseded by' link to $adr"
					echo "  (v1: flagged, not blocking)"
				fi
			fi
		fi
	done < <(fd --type f --extension md . "$ADR_DIR" 2>/dev/null | sort)
	echo "ADR supersession checks complete."
else
	echo "! No docs/adr/ directory found"
fi

echo "=== docs: all checks complete ==="
