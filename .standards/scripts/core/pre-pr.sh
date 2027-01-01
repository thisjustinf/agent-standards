#!/usr/bin/env bash

# pre-pr - PR gate: git hygiene, pr:policy, verify, test, conditional verify-int

# agent-guard, evidence block. Ordered, fail-closed. Prints evidence block for PR body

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

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) )"
if [ -z "${STANDARDS_DIR:-}" ]; then
	if [ -d "$ROOT_DIR/.standards/arch" ]; then
		STANDARDS_DIR="$ROOT_DIR/.standards"
	else
		STANDARDS_DIR="$ROOT_DIR/standards"
	fi
fi

require_tool rg "pre-pr evaluates changed paths with ripgrep"

BRANCH="$(git rev-parse --abbrev-ref HEAD)"
BASE="$(git merge-base origin/main HEAD)"

echo "=== pre-pr: PR gate ==="
echo "Branch: $BRANCH"
echo "Base (merge-base with origin/main): $BASE"

# --- 1. Git hygiene ---

echo "-> Git hygiene"

# Branch type check: must match <type>/<slice-or-adr>-<short-slug>

TYPE_PREFIX=$(echo "$BRANCH" | cut -d'/' -f1)
VALID_TYPES="feat fix docs test refactor chore perf revert adr"
IS_VALID=false
for v in $VALID_TYPES; do
	if [ "$TYPE_PREFIX" = "$v" ]; then
		IS_VALID=true
		break
	fi
done

if [ "$IS_VALID" = "false" ] && [ "$BRANCH" != "release-please--branches--main" ]; then
	echo "FATAL: Branch type '$TYPE_PREFIX' not in valid types: $VALID_TYPES"
	exit 1
fi
if [ "$BRANCH" = "release-please--branches--main" ]; then
	echo "  Recognized generated Release Please branch."
fi

# Not on main

if [ "$BRANCH" = "main" ]; then
	echo "FATAL: Cannot PR from main"
	exit 1
fi

# Clean working tree (no uncommitted changes)

if ! git diff-index --quiet HEAD --; then
	echo "FATAL: Working tree is not clean (uncommitted changes)"
	exit 1
fi

# No merge commits since merge-base

if git log --oneline "$BASE"..HEAD | rg -q "^Merge"; then
	echo "FATAL: Branch contains merge commits since merge-base"
	exit 1
fi

# Not behind origin/main (stale base)

if git log --oneline origin/main..HEAD 2>/dev/null | wc -l | rg -q "[1-9]"; then
	echo "INFO: Branch is behind origin/main; rebase recommended before opening PR"

# Don't fail, just inform

fi

echo "  Git hygiene passed."

# --- 2. pr:policy diff rules ---

echo "-> pr:policy diff rules vs merge-base $BASE"

# Check for required ADR on policy/tool-pin/dependency changes

CHANGED_FILES=$(git diff --name-only "$BASE" HEAD)

# Example: if policy/tool-pin/fixture changed, require ADR

if printf '%s\n' "$CHANGED_FILES" | rg -qi "\.standards/(arch|configs|task-pins)|standards/slice-allowlist"; then
	echo "  Changed standards rules/fixtures - ADR requirement enforced via pr:contract later"
fi

echo "  pr:policy checks passed."

# --- 3. mise run verify ---

echo "-> mise run verify (fast static only, no unit tests)"
if ! mise run verify; then
	echo "verify failed - cannot open PR"
	exit 1
fi
echo "verify: PASSED."

# --- 4. mise run test ---

echo "-> mise run test (detected language suites, no automatic retries)"
if ! mise run test; then
	echo "test failed - cannot open PR"
	exit 1
fi
echo "test: PASSED."
STANDARDS_CHECKS_RUN="verify,test"

# --- 5. Conditional verify-int ---

echo "-> Conditional verify-int check"

# Required when changed paths intersect integration/container paths

CHANGED_INTEGRATION=$(printf '%s\n' "$CHANGED_FILES" | rg -ci "docker-compose|standards.toml|fixtures/stack|up.sh|down.sh|diag.sh" || true)
if [ "$CHANGED_INTEGRATION" -gt 0 ]; then
	echo "  Changed paths require verify-int..."
	if ! command -v docker &>/dev/null; then
		echo "  ! Docker not available - failing closed"
		exit 1
	fi
	if ! mise run verify-int; then
		echo "verify-int failed"
		exit 1
	fi
	echo "verify-int: PASSED."
	STANDARDS_CHECKS_RUN+=",verify-int"
else
	echo "  No integration paths touched; verify-int not required (recorded as 'not required: paths untouched')."
fi

# --- 6. agent-guard ---

echo "-> agent-guard receipt"
STANDARDS_CHECKS_RUN+=",agent-guard"
export STANDARDS_CHECKS_RUN
if ! bash "$SCRIPT_DIR/agent-guard.sh"; then
	echo "agent-guard failed"
	exit 1
fi
echo "agent-guard: PASSED."

# --- 7. standards:selftest (if in standards repo or payload changed) ---

echo "-> standards:selftest"
SELFTEST_RESULT="skipped (not in standards repo)"
if [ -f "$STANDARDS_DIR/scripts/governance/standards-selftest.sh" ]; then
	if ! bash "$STANDARDS_DIR/scripts/governance/standards-selftest.sh"; then
		echo "standards:selftest failed"
		exit 1
	fi
	echo "standards:selftest: PASSED."
	SELFTEST_RESULT="PASS"
else
	echo "! No standards-selftest.sh; skipping (only in standards repo)"
fi

# --- 8. Evidence block output ---

echo "-> Generating evidence block for PR body..."
if [ "${CHANGED_INTEGRATION:-0}" -gt 0 ]; then
	VERIFY_INT_RESULT="required (passed)"
else
	VERIFY_INT_RESULT="not required (no integration paths touched)"
fi
CHANGED_COUNT=$(printf '%s\n' "$CHANGED_FILES" | rg -c . || true)
EVIDENCE=$(
	cat <<EOF
| Check | Result |
| --- | --- |
| Branch | \`$BRANCH\` |
| Base commit | \`$BASE\` |
| Changed files | $CHANGED_COUNT |
| verify | PASS |
| test | PASS |
| verify-int | $VERIFY_INT_RESULT |
| agent-guard | PASS (no suppressed rules) |
| standards-selftest | $SELFTEST_RESULT |
EOF
)

# Print the evidence block - user will paste into PR body

echo "$EVIDENCE"

echo ""
echo "=== pre-pr: ALL CHECKS PASSED ==="
echo "Copy the evidence table above into your PR body between the"
echo "pr-contract evidence markers (see .github/pull_request_template.md)."
echo "Then run: mise run pr:contract -- --title \"<title>\" --body-file <pr-body-file>"
echo "Then: git push origin $BRANCH"
