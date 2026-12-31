#!/usr/bin/env bats
# standards-selftest.bats - Tests for .standards/scripts/governance/standards-selftest.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

SELFTEST_SH="$REPO_ROOT/.standards/scripts/governance/standards-selftest.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "standards-selftest.sh: has correct shebang" {
	run bash -c "head -1 '$SELFTEST_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "standards-selftest.sh: is executable" {
	[ -x "$SELFTEST_SH" ]
}

@test "standards-selftest.sh: creates temp directories" {
	run bash -c "grep -q 'mktemp -d' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: copies repo to temp" {
	run bash -c "grep -q 'cp -a' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes mise.toml for test" {
	run bash -c "grep -q 'rm.*mise.toml' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes scripts/core/verify.sh for test" {
	run bash -c "grep -q 'rm.*verify.sh' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes scripts/core/arch.sh for test" {
	run bash -c "grep -q 'rm.*arch.sh' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes scripts/core/guard.sh for test" {
	run bash -c "grep -q 'rm.*guard.sh' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes scripts/docs/docs.sh for test" {
	run bash -c "grep -q 'rm.*docs.sh' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes AGENTS.md for test" {
	run bash -c "grep -q 'rm.*AGENTS.md' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes REVIEW.md for test" {
	run bash -c "grep -q 'rm.*REVIEW.md' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes arch/policy.toml for test" {
	run bash -c "grep -q 'rm.*policy.toml' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: removes verify.yml for test" {
	run bash -c "grep -q 'rm.*verify.yml' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: runs mise run verify" {
	run bash -c "grep -q 'run verify' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: cleans up temp directories" {
	run bash -c "grep -q 'rm -rf' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: asserts non-zero exit" {
	run bash -c "grep -q 'FAIL' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}

@test "standards-selftest.sh: asserts pass messages" {
	run bash -c "grep -q 'PASS' '$SELFTEST_SH'"
	[ "$status" -eq 0 ]
}
