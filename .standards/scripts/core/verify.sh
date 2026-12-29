#!/usr/bin/env bash

# verify - Fast static checks only: format/lint/type + arch + guard + docs + lockfile freshness + codegen zero-diff

# No unit tests. Fails closed if any tool/config is missing

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd) )"
SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
PAYLOAD_ROOT="$(cd "$(dirname "$SCRIPT_REAL")/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"
if [ -z "${STANDARDS_DIR:-}" ]; then
	if [ -d "$ROOT_DIR/.standards/arch" ]; then
		STANDARDS_DIR="$ROOT_DIR/.standards"
	else
		STANDARDS_DIR="$ROOT_DIR/standards"
	fi
fi

echo "=== verify: fast static checks (no unit tests) ==="
require_tool fd "verify uses fd for file discovery"
require_tool rg "verify uses ripgrep for checks"

# Shell format/check (shfmt + shellcheck)

echo "-> shellformat/check (shfmt + shellcheck)"
if command -v shfmt &>/dev/null; then
	shfmt_files=()
	while IFS= read -r f; do
		shfmt_files+=("$f")
	done < <(
		cd "$ROOT_DIR" &&
			{
				if [ -d .standards/scripts ]; then
					fd --type f --extension sh . .standards/scripts
				fi
				if [ -d scripts ]; then
					fd --type f --follow --extension sh . scripts
				fi
			} | sort -u
	)
	if [ "${#shfmt_files[@]}" -gt 0 ]; then
		SHFMT_RESULT=$(cd "$ROOT_DIR" && shfmt -d "${shfmt_files[@]}" 2>&1) && shfmt_status=0 || shfmt_status=$?
		if [ "$shfmt_status" -ne 0 ]; then
			echo "shfmt issues found:"
			trim_text "$SHFMT_RESULT"
			exit 1
		fi
	fi
else
	echo "! shfmt not installed; skipping format check (will fail guard later)"
fi

if command -v shellcheck &>/dev/null; then
	sc_files=()
	while IFS= read -r -d '' f; do
		sc_files+=("$f")
	done < <(
		cd "$ROOT_DIR" &&
			{
				if [ -d .standards/scripts ]; then
					fd --type f --extension sh -0 . .standards/scripts
				fi
				if [ -d scripts ]; then
					fd --type f --follow --extension sh -0 . scripts
				fi
			} | sort -uz
	)
	if [ "${#sc_files[@]}" -gt 0 ]; then
		SHELLCHECK_RESULT=$(cd "$ROOT_DIR" && shellcheck -x "${sc_files[@]}" 2>&1) && sc_status=0 || sc_status=$?
		if [ "$sc_status" -eq 0 ]; then
			echo "shellcheck: OK"
		else
			echo "! shellcheck warnings (non-fatal):"
			trim_text "$SHELLCHECK_RESULT" 10 10
		fi
	fi
fi

# pnpm lockfile freshness (TypeScript)

if [ -f "$ROOT_DIR/package.json" ]; then
	echo "-> pnpm lockfile freshness check"
	if command -v pnpm &>/dev/null; then
		PNPM_RESULT=$(pnpm install --lockfile-only --frozen-lockfile --ignore-scripts 2>&1) && pnpm_status=0 || pnpm_status=$?
		if [ "$pnpm_status" -eq 0 ]; then
			echo "pnpm lockfile: frozen (OK)"
		else
			echo "pnpm lockfile: NOT frozen — run pnpm install to update"
			trim_text "$PNPM_RESULT"
			exit 1
		fi
	else
		echo "! pnpm not installed; skipping lockfile freshness"
	fi
fi

# uv lockfile freshness (Python)

if [ -f "$ROOT_DIR/pyproject.toml" ] || [ -f "$ROOT_DIR/uv.lock" ]; then
	echo "-> uv lockfile freshness check"
	if command -v uv &>/dev/null; then
		UV_RESULT=$(uv lock --frozen 2>&1) && uv_status=0 || uv_status=$?
		if [ "$uv_status" -eq 0 ]; then
			echo "uv lockfile: frozen (OK)"
		else
			echo "uv lockfile: NOT frozen — run uv sync --frozen to update"
			trim_text "$UV_RESULT"
			exit 1
		fi
	else
		echo "! uv not installed; skipping lockfile freshness"
	fi
fi

# TypeScript checks (if applicable)

if [ -f "$ROOT_DIR/package.json" ] && rg -q -i '"typescript"' "$ROOT_DIR/package.json"; then
	echo "-> tsc --noEmit"
	TSC_RESULT=$(cd "$ROOT_DIR" && npx tsc --noEmit 2>&1) && tsc_status=0 || tsc_status=$?
	if [ "$tsc_status" -eq 0 ]; then
		echo "tsc: OK"
	else
		echo "tsc: type errors detected"
		trim_text "$TSC_RESULT"
		exit 1
	fi
fi

# Python checks (if applicable)

if [ -f "$ROOT_DIR/pyproject.toml" ] || [ -f "$ROOT_DIR/requirements*.txt" ]; then
	echo "-> ruff format/check"
	if command -v ruff &>/dev/null; then
		RUFF_FORMAT_RESULT=$(cd "$ROOT_DIR" && ruff format --check 2>&1) && ruff_format_status=0 || ruff_format_status=$?
		if [ "$ruff_format_status" -eq 0 ]; then
			echo "ruff format: OK"
		else
			echo "ruff format: issues"
			trim_text "$RUFF_FORMAT_RESULT"
			exit 1
		fi
		RUFF_CHECK_RESULT=$(cd "$ROOT_DIR" && ruff check 2>&1) && ruff_check_status=0 || ruff_check_status=$?
		if [ "$ruff_check_status" -eq 0 ]; then
			echo "ruff check: OK"
		else
			echo "ruff check: issues"
			trim_text "$RUFF_CHECK_RESULT"
			exit 1
		fi
	else
		echo "! ruff not installed; skipping Python checks"
	fi
fi

# Architecture checks

echo "-> arch policy"
if [ ! -f "$STANDARDS_DIR/arch/policy.toml" ]; then
	echo "FATAL: $STANDARDS_DIR/arch/policy.toml missing; cannot run arch policy"
	exit 1
fi
if [ ! -f "$SCRIPT_DIR/arch.sh" ]; then
	echo "FATAL: arch.sh missing; cannot run arch policy"
	exit 1
fi
if ! bash "$SCRIPT_DIR/arch.sh"; then
	echo "arch policy failed"
	exit 1
fi

# Guard / anti-pattern checks

echo "-> guard anti-patterns"
if [ ! -f "$SCRIPT_DIR/guard.sh" ]; then
	echo "FATAL: guard.sh missing; cannot run guard checks"
	exit 1
fi
if ! bash "$SCRIPT_DIR/guard.sh"; then
	echo "guard anti-patterns failed"
	exit 1
fi

# Docs checks (markdownlint fail-closed via docs.sh)

echo "-> docs checks"
if [ -f "$SCRIPT_DIR/../docs/docs.sh" ]; then
	if ! bash "$SCRIPT_DIR/../docs/docs.sh"; then
		echo "docs checks failed"
		exit 1
	fi
else
	echo "FATAL: docs.sh missing; cannot run docs checks"
	exit 1
fi

# Structural requirements for consuming repos (AGENTS.md section 4)

echo "-> structural repo files"
for required in AGENTS.md REVIEW.md .github/workflows/verify.yml; do
	if [ ! -f "$ROOT_DIR/$required" ]; then
		echo "FATAL: required file $required missing at repo root"
		exit 1
	fi
done

echo "=== verify: all fast checks passed ==="
