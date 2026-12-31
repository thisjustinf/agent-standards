#!/usr/bin/env bats

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
PR_CONTRACT="$REPO_ROOT/.standards/scripts/governance/pr-contract.sh"
BODY_FILE=""

setup() {
	BODY_FILE="$(mktemp)"
	cat >"$BODY_FILE" <<'BODY'
# Pull Request

## Summary

Change summary.

## Scope & links

Ref: #1
No-ADR: No architecture decision required.

## Risk & rollback

Flags: none
Rollback: Revert this change.
Migration/data: None.

## Verification

<!-- pr-contract:evidence:start -->
| Check | Result |
| --- | --- |
| verify | PASS |
<!-- pr-contract:evidence:end -->

Conditional checks: Not required: no integration paths touched.

## Review focus

Review focus: test contract validation.
BODY
}

teardown() {
	rm -f "$BODY_FILE"
}

@test "accepts a complete PR contract" {
	run bash "$PR_CONTRACT" --title "fix(governance): test contract validation" --branch "fix/test-contract-validation" --body-file "$BODY_FILE"
	[ "$status" -eq 0 ]
	[[ "$output" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "rejects a title outside Conventional Commits" {
	run bash "$PR_CONTRACT" --title "test contract validation" --branch "fix/test-contract-validation" --body-file "$BODY_FILE"
	[ "$status" -ne 0 ]
	[[ "$output" == *"does not match Conventional Commits pattern"* ]]
}

@test "rejects a PR body missing required rollback details" {
	sed -i '/^Rollback:/d' "$BODY_FILE"
	run bash "$PR_CONTRACT" --title "fix(governance): test contract validation" --branch "fix/test-contract-validation" --body-file "$BODY_FILE"
	[ "$status" -ne 0 ]
	[[ "$output" == *"Missing 'Rollback:' section"* ]]
}
