#!/usr/bin/env bats
# test-sh.bats - Tests for .standards/scripts/core/test.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

TEST_SH="$REPO_ROOT/.standards/scripts/core/test.sh"

setup() {
	cd "$REPO_ROOT"
}

# --- test.sh ---

@test "test.sh: has correct shebang" {
	run bash -c "head -1 '$TEST_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "test.sh: is executable" {
	[ -x "$TEST_SH" ]
}

@test "test.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: runs consumer smoke test if present" {
	run bash -c "grep -q 'consumer-smoke' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: runs pytest with shuffle when pyproject.toml exists" {
	run bash -c "grep -q 'pytest' '$TEST_SH' && grep -q 'random-seed' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: runs Jest with shuffle when package.json has jest" {
	run bash -c "grep -q 'jest' '$TEST_SH' && grep -q 'shuffle' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: runs cargo test for Rust projects" {
	run bash -c "grep -q 'cargo test' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: prints TEST_SEED for reproducibility" {
	run bash -c "grep -q 'TEST_SEED' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: handles no-runner fallback" {
	run bash -c "grep -q 'no-runner' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: uses mktemp for test output capture" {
	run bash -c "grep -q 'mktemp' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: cleans up temp files" {
	run bash -c "grep -q 'rm -f' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: prints completion marker" {
	run bash -c "grep -q 'test: complete' '$TEST_SH'"
	[ "$status" -eq 0 ]
}
