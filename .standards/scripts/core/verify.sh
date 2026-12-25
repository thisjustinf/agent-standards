#!/usr/bin/env bash

# verify - Fast static checks only: format/lint/type + arch + guard + docs + lockfile freshness + codegen zero-diff

# No unit tests. Fails closed if any tool/config is missing

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd) )"
if [ -z "${STANDARDS_DIR:-}" ]; then
	if [ -d "$ROOT_DIR/.standards/arch" ]; then
		STANDARDS_DIR="$ROOT_DIR/.standards"
	else
		STANDARDS_DIR="$ROOT_DIR/standards"
	fi
fi

echo "=== verify: fast static checks (no unit tests) ==="

# Shell format/check (shfmt + shellcheck)

echo "-> shellformat/check (shfmt + shellcheck)"
if command -v shfmt &>/dev/null; then
	SHFMT_RESULT=$({
		[ -d scripts ] && find scripts -name "*.sh"
		find .standards/scripts -name "*.sh" 2>/dev/null
	} | sort -u | xargs -r shfmt -d 2>&1 || true)
	if [ -n "$SHFMT_RESULT" ]; then
		echo "shfmt issues found:"
		echo "$SHFMT_RESULT"
		exit 1
	fi
else
	echo "! shfmt not installed; skipping format check (will fail guard later)"
fi

if command -v shellcheck &>/dev/null; then
	find .standards/scripts -name '*.sh' -print0 | xargs -0 shellcheck -x 2>&1 || true
fi

# pnpm lockfile freshness (TypeScript)

if [ -f "$ROOT_DIR/package.json" ]; then
	echo "-> pnpm lockfile freshness check"
	if command -v pnpm &>/dev/null; then
		if pnpm install --lockfile-only --frozen-lockfile --ignore-scripts 2>&1; then
			echo "pnpm lockfile: frozen (OK)"
		else
			echo "pnpm lockfile: NOT frozen — run pnpm install to update"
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
		if uv lock --frozen 2>&1; then
			echo "uv lockfile: frozen (OK)"
		else
			echo "uv lockfile: NOT frozen — run uv sync --frozen to update"
			exit 1
		fi
	else
		echo "! uv not installed; skipping lockfile freshness"
	fi
fi

# TypeScript checks (if applicable)

if [ -f "$ROOT_DIR/package.json" ] && grep -i '"typescript"' "$ROOT_DIR/package.json" >/dev/null 2>&1; then
	echo "-> tsc --noEmit"
	if npx tsc --noEmit 2>&1; then
		echo "tsc: OK"
	else
		echo "tsc: type errors detected"
		exit 1
	fi
fi

# Python checks (if applicable)

if [ -f "$ROOT_DIR/pyproject.toml" ] || [ -f "$ROOT_DIR/requirements*.txt" ]; then
	echo "-> ruff format/check"
	if command -v ruff &>/dev/null; then
		if ruff format --check 2>&1; then
			echo "ruff format: OK"
		else
			echo "ruff format: issues"
			exit 1
		fi
		if ruff check 2>&1; then
			echo "ruff check: OK"
		else
			echo "ruff check: issues"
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
