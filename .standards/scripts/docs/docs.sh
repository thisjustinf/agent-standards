#!/usr/bin/env bash

# docs - markdownlint-cli2, lychee offline (default), path/task/ADR reference checks

# bidirectional Supersedes/Superseded-by link checks

# Offline-first; online only when STANDARDS_DOCS_ONLINE=1
# Lint is check-only unless STANDARDS_DOCS_FIX=1 (auto-fix tracked .md only)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd) )"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== docs: documentation drift checks ==="

# markdownlint-cli2 — tracked Markdown files only, never the whole tree.
# Passing $ROOT_DIR made cli2 lint (and --fix) non-Markdown files such as
# .git/config, *.toml, and .github/allowed_signers, corrupting them.
# Check-only by default; set STANDARDS_DOCS_FIX=1 to auto-fix tracked .md.

if command -v markdownlint-cli2 &>/dev/null; then
	echo "-> markdownlint-cli2 on tracked .md files"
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
			md_files+=(".standards/${f#"$ROOT_DIR"/.standards/}")
		done < <(find "$ROOT_DIR/.standards" -name '*.md' -type f | sort)
	fi
	if [ "${#md_files[@]}" -eq 0 ]; then
		while IFS= read -r f; do
			md_files+=("${f#"$ROOT_DIR"/}")
		done < <(find "$ROOT_DIR" -name '*.md' -type f -not -path '*/.git/*' -not -path '*/node_modules/*' -not -path '*/.agent-receipts/*' | sort)
	fi
	if [ "${#md_files[@]}" -eq 0 ]; then
		echo "! markdownlint-cli2: no tracked .md files found; skipping lint"
	else
		lint_args=()
		if [ "${STANDARDS_DOCS_FIX:-0}" = "1" ]; then
			lint_args+=(--fix)
			echo "  STANDARDS_DOCS_FIX=1: auto-fixing tracked .md files"
		fi
		lint_output="$(cd "$ROOT_DIR" && markdownlint-cli2 "${lint_args[@]}" "${md_files[@]}" 2>&1)" && lint_status=0 || lint_status=$?
		if [ "$lint_status" -ne 0 ]; then
			echo "ERROR: markdownlint-cli2 issues detected (fail-closed;"
			echo "  fix them or run STANDARDS_DOCS_FIX=1 mise run docs)"
			echo "$lint_output" | head -n 50
			exit 1
		else
			echo "markdownlint-cli2: OK"
		fi
	fi
else
	echo "FATAL: markdownlint-cli2 not installed; cannot run docs lint (run via mise)"
	exit 1
fi

# lychee offline link check

if command -v lychee &>/dev/null; then
	echo "-> lychee offline link check"
	if [ "${STANDARDS_DOCS_ONLINE:-0}" = "1" ]; then
		echo "  STANDARDS_DOCS_ONLINE=1: including external URLs"
		if ! lychee --offline "$ROOT_DIR" 2>&1; then
			echo "lychee: broken links found"
			exit 1
		fi
	else
		echo "  STANDARDS_DOCS_ONLINE not set: offline-only mode (no external URLs)"
		if ! lychee --offline "$ROOT_DIR" 2>&1; then
			echo "lychee: broken links found"
			exit 1
		else
			echo "lychee offline: OK"
		fi
	fi
else
	echo "FATAL: lychee not installed; cannot run offline link check (run via mise)"
	exit 1
fi

# Path and task reference checks

echo "-> Checking docs reference mise run tasks exist..."
for task in bootstrap verify verify-int arch guard docs diag up down pre-pr standards_selftest pr_contract repo_audit test agent_guard skills release; do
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
	adr_files=($(ls "$ADR_DIR"/*.md 2>/dev/null || true))
	for adr in "${adr_files[@]}"; do
		if grep -i "supersedes" "$adr" >/dev/null 2>&1; then
			target=$(grep -i "supersedes" "$adr" | head -1 | awk '{print $2}' | tr -d "[]")
			if [ -n "$target" ] && [ -f "$ADR_DIR/${target}.md" ]; then
				if ! grep -i "superseded by" "$ADR_DIR/${target}.md" >/dev/null 2>&1; then
					echo "! ADR ${target}.md missing 'Superseded by' link to $adr"
					echo "  (v1: flagged, not blocking)"
				fi
			fi
		fi
	done
	echo "ADR supersession checks complete."
else
	echo "! No docs/adr/ directory found"
fi

echo "=== docs: all checks complete ==="
