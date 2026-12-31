#!/usr/bin/env bats
# verify-integration.bats - Tests for .standards/scripts/infra/verify-integration.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

VERIFY_INT_SH="$REPO_ROOT/.standards/scripts/infra/verify-integration.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "verify-integration.sh: has correct shebang" {
	run bash -c "head -1 '$VERIFY_INT_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "verify-integration.sh: is executable" {
	[ -x "$VERIFY_INT_SH" ]
}

@test "verify-integration.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$VERIFY_INT_SH'"
	[ "$status" -eq 0 ]
}

@test "verify-integration.sh: checks for Docker availability" {
	run bash -c "grep -q 'command -v docker' '$VERIFY_INT_SH'"
	[ "$status" -eq 0 ]
}

@test "verify-integration.sh: checks for docker compose" {
	run bash -c "grep -q 'docker compose' '$VERIFY_INT_SH'"
	[ "$status" -eq 0 ]
}

@test "verify-integration.sh: runs docker compose up" {
	run bash -c "grep -q 'compose up' '$VERIFY_INT_SH'"
	[ "$status" -eq 0 ]
}

@test "verify-integration.sh: checks for fixtures/stack directory" {
	run bash -c "grep -q 'fixtures/stack' '$VERIFY_INT_SH'"
	[ "$status" -eq 0 ]
}

@test "verify-integration.sh: uses compose profiles" {
	run bash -c "grep -q 'profile' '$VERIFY_INT_SH'"
	[ "$status" -eq 0 ]
}

@test "verify-integration.sh: lists fixture files" {
	run bash -c "grep -q 'ls ' '$VERIFY_INT_SH'"
	[ "$status" -eq 0 ]
}
