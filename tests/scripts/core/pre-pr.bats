#!/usr/bin/env bats
# pre-pr.bats - Tests for .standards/scripts/core/pre-pr.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

PRE_PR_SH="$REPO_ROOT/.standards/scripts/core/pre-pr.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "pre-pr.sh: has correct shebang" {
	run bash -c "head -1 '$PRE_PR_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "pre-pr.sh: is executable" {
	[ -x "$PRE_PR_SH" ]
}

@test "pre-pr.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: validates branch type prefix" {
	run bash -c "grep -q 'VALID_TYPES' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: recognizes generated Release Please branch" {
	run bash -c "grep -Fq 'release-please--branches--main' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: rejects PRs from main" {
	run bash -c "grep -q 'Cannot PR from main' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: checks for clean working tree" {
	run bash -c "grep -q 'git diff-index' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: checks for merge commits" {
	run bash -c "grep -q 'Merge' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: calls mise run verify" {
	run bash -c "grep -q 'mise run verify' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: calls mise run test" {
	run bash -c "grep -q 'mise run test' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: conditionally calls mise run verify-int" {
	run bash -c "grep -q 'mise run verify-int' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: calls agent-guard" {
	run bash -c "grep -q 'agent-guard' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: checks for ADR on policy changes" {
	run bash -c "grep -q 'ADR' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: generates evidence block" {
	run bash -c "grep -q 'EVIDENCE' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}
