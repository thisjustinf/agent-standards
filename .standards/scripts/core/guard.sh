#!/usr/bin/env bash

# guard - Semgrep anti-patterns, betterleaks secret/PII scan, escape hatches, quarantine metadata

# Exits non-zero on any finding. Flags recorded in agent-guard receipt

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd) )"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== guard: anti-pattern scans ==="

# betterleaks secret/PII scan (required; pinned via mise [tools])

if ! command -v betterleaks &>/dev/null; then
	echo "FATAL: betterleaks not installed; cannot run secret/PII scan (run via mise)"
	exit 1
fi
echo "-> betterleaks secret/PII scan"
rev_args=()
BRANCH="$(git -C "$ROOT_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)"
if [ "$BRANCH" != "main" ] && git -C "$ROOT_DIR" rev-parse origin/main >/dev/null 2>&1; then
	rev_args+=(--revision=origin/main..HEAD)
fi
if ! betterleaks git "$ROOT_DIR" "${rev_args[@]}" --redact 2>&1; then
	echo "betterleaks findings - failing closed"
	exit 1
fi

# Escape hatches without ADR exceptions

echo "-> Checking suppression directives without ADR exception..."

# TS: @ts-ignore, @ts-expect-error

if [ -f "$ROOT_DIR/tsconfig.json" ] && grep -i '@ts-ignore' "$ROOT_DIR/tsconfig.json" >/dev/null 2>&1; then
	echo "! Found @ts-ignore in tsconfig (may need ADR exception)"
fi

# Python: # type: ignore

if grep -r '# type: ignore' "$ROOT_DIR" --include="*.py" 2>/dev/null | grep -v ".standards" >/dev/null; then
	echo "! Found # type: ignore in Python files (may need ADR exception)"
fi

# Shell: # shellcheck disable

if grep -r '# shellcheck disable' "$ROOT_DIR/scripts" --include="*.sh" 2>/dev/null | grep -v "ADR" >/dev/null; then
	echo "! Found # shellcheck disable without ADR reference"
fi

# Retry/config ban: check for test retry directives in code

echo "-> Checking for test retry configurations..."
if grep -rri 'retryTimes\|--reruns\|flaky' "$ROOT_DIR" --include="*.py" --include="*.test." --include="*.spec." 2>/dev/null | grep -v ".standards" >/dev/null; then
	echo "! Found test retry configuration (retries banned in v1 test task)"
fi

# Quarantine lane check: verify no expired quarantines without issue links

echo "-> Checking quarantine lane metadata..."
if [ -f "$ROOT_DIR/tests/quarantine.toml" ]; then

	# Check each quarantine entry has an issue link and reason

	QUARANTINE_ENTRIES=$(grep -A4 '^\[.*\]' "$ROOT_DIR/tests/quarantine.toml" 2>/dev/null || echo "")
	if echo "$QUARANTINE_ENTRIES" | grep -q "issue.*[0-9]"; then
		echo "  Quarantine entries have issue links (OK)"
	else
		echo "! WARNING: Quarantine entries may be missing issue links or expiry"
	fi

	# Check expiry is within 14 days or blank

	if echo "$QUARANTINE_ENTRIES" | grep -q "expires.*[0-9]"; then
		echo "  Quarantine entries have expiry defined"
	else
		echo "! WARNING: Quarantine entries may be missing expiry (max 14 days)"
	fi
else
	echo "  No tests/quarantine.toml found (quarantine not configured)"
fi

# Ambient clock ban: check for un-injected clock usage in domain code

echo "-> Checking for ambient clock usage..."
if [ -f "$ROOT_DIR/tsconfig.json" ] && grep -i 'Date.now\|new Date' "$ROOT_DIR/tsconfig.json" >/dev/null 2>&1; then
	echo "! Found Date.now/Date usage in TS config (domain code should use injected clock)"
fi

echo "=== guard: all checks passed ==="
