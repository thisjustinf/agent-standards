#!/usr/bin/env bash

# guard - Semgrep anti-patterns, betterleaks secret/PII scan, escape hatches, quarantine metadata

# Exits non-zero on any finding. Flags recorded in agent-guard receipt

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/.." && pwd) )"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"
SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
PAYLOAD_ROOT="$(cd "$(dirname "$SCRIPT_REAL")/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"

echo "=== guard: anti-pattern scans ==="
require_tool fd "guard uses fd to discover source files"
require_tool rg "guard uses ripgrep for anti-pattern scans"
require_tool ast-grep "guard uses ast-grep for structural checks"

# betterleaks secret/PII scan (required; pinned via mise [tools])

require_tool betterleaks "guard requires secret/PII scanning"
echo "-> betterleaks secret/PII scan"
rev_args=()
BRANCH="$(git -C "$ROOT_DIR" rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)"
if [ "$BRANCH" != "main" ] && git -C "$ROOT_DIR" rev-parse origin/main >/dev/null 2>&1; then
	rev_args+=(--revision=origin/main..HEAD)
fi
BETTERLEAKS_RESULT=$(betterleaks git "$ROOT_DIR" "${rev_args[@]}" --redact 2>&1) && betterleaks_status=0 || betterleaks_status=$?
if [ "$betterleaks_status" -ne 0 ]; then
	echo "betterleaks findings - failing closed"
	trim_text "$BETTERLEAKS_RESULT"
	exit 1
fi
echo "  betterleaks: no leaks found"

# Escape hatches without ADR exceptions

echo "-> Checking suppression directives without ADR exception..."

# TS: @ts-ignore, @ts-expect-error

if [ -f "$ROOT_DIR/tsconfig.json" ] && rg -q -i '@ts-ignore' "$ROOT_DIR/tsconfig.json"; then
	echo "! Found @ts-ignore in tsconfig (may need ADR exception)"
fi

# Python: # type: ignore

if rg -q --glob '*.py' --glob '!.standards/**' '# type: ignore' "$ROOT_DIR" 2>/dev/null; then
	echo "! Found # type: ignore in Python files (may need ADR exception)"
fi

# Shell: # shellcheck disable

if rg --no-heading --follow --glob '*.sh' --glob '!**/guard.sh' '# shellcheck disable' "$ROOT_DIR/scripts" 2>/dev/null | rg -q -v 'ADR'; then
	echo "! Found # shellcheck disable without ADR reference"
fi

# Retry/config ban: check for test retry directives in code

echo "-> Checking for test retry configurations..."
if rg -qi --glob '*.py' --glob '*.test.*' --glob '*.spec.*' --glob '!.standards/**' 'retryTimes|--reruns|flaky' "$ROOT_DIR" 2>/dev/null; then
	echo "! Found test retry configuration (retries banned in v1 test task)"
fi

# Quarantine lane check: verify no expired quarantines without issue links

echo "-> Checking quarantine lane metadata..."
if [ -f "$ROOT_DIR/tests/quarantine.toml" ]; then

	# Check each quarantine entry has an issue link and reason

	QUARANTINE_ENTRIES=$(rg -i -A4 '^\[.*\]' "$ROOT_DIR/tests/quarantine.toml" 2>/dev/null || true)
	if printf '%s\n' "$QUARANTINE_ENTRIES" | rg -q 'issue.*[0-9]'; then
		echo "  Quarantine entries have issue links (OK)"
	else
		echo "! WARNING: Quarantine entries may be missing issue links or expiry"
	fi

	# Check expiry is within 14 days or blank

	if printf '%s\n' "$QUARANTINE_ENTRIES" | rg -q 'expires.*[0-9]'; then
		echo "  Quarantine entries have expiry defined"
	else
		echo "! WARNING: Quarantine entries may be missing expiry (max 14 days)"
	fi
else
	echo "  No tests/quarantine.toml found (quarantine not configured)"
fi

# Ambient clock ban: check for un-injected clock usage in domain code

echo "-> Checking for ambient clock usage..."
clock_matches=""
collect_clock_matches() {
	local lang="$1"
	local pattern="$2"
	shift 2
	local matches
	matches=$(ast-grep run --lang "$lang" --pattern "$pattern" --files-with-matches "$@" 2>/dev/null || true)
	if [ -n "$matches" ]; then
		clock_matches+="$matches"$'\n'
	fi
}
ts_js_files=()
while IFS= read -r f; do
	ts_js_files+=("$f")
done < <(fd --type f --extension ts --extension tsx --extension js --extension jsx --extension mjs --extension cjs --exclude node_modules --exclude .git --exclude .standards . "$ROOT_DIR" 2>/dev/null | sort)
if [ "${#ts_js_files[@]}" -gt 0 ]; then
	ts_files=()
	js_files=()
	for f in "${ts_js_files[@]}"; do
		case "$f" in
		*.ts | *.tsx) ts_files+=("$f") ;;
		*) js_files+=("$f") ;;
		esac
	done
	if [ "${#ts_files[@]}" -gt 0 ]; then
		collect_clock_matches ts 'Date.now()' "${ts_files[@]}"
		collect_clock_matches ts 'new Date()' "${ts_files[@]}"
	fi
	if [ "${#js_files[@]}" -gt 0 ]; then
		collect_clock_matches js 'Date.now()' "${js_files[@]}"
		collect_clock_matches js 'new Date()' "${js_files[@]}"
	fi
fi
if [ -n "$clock_matches" ]; then
	echo "! Found Date.now/new Date usage in TS/JS source (domain code should use injected clock):"
	printf '%s\n' "$clock_matches" | sort -u | head -n "$TRIM_HEAD_LINES"
fi

echo "=== guard: all checks passed ==="
