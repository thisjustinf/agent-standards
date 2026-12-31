#!/usr/bin/env bats
# test-sh.bats - Tests for .standards/scripts/core/test.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

TEST_SH="$REPO_ROOT/.standards/scripts/core/test.sh"
TEST_FIXTURE=""

setup() {
	cd "$REPO_ROOT"
}

teardown() {
	if [ -n "$TEST_FIXTURE" ]; then
		rm -rf "$TEST_FIXTURE"
	fi
}

make_test_fixture() {
	TEST_FIXTURE="$(mktemp -d)"
	mkdir -p "$TEST_FIXTURE/tests/scripts" "$TEST_FIXTURE/bin"
	git -C "$TEST_FIXTURE" init -q
	cat >"$TEST_FIXTURE/bin/bats" <<'BATS'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$BATS_ARGS_FILE"
exit "${BATS_EXIT_CODE:-0}"
BATS
	chmod +x "$TEST_FIXTURE/bin/bats"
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

@test "test.sh: runs shell tests recursively with BATS" {
	make_test_fixture
	run env \
		GIT_DIR="$TEST_FIXTURE/.git" \
		GIT_WORK_TREE="$TEST_FIXTURE" \
		PATH="$TEST_FIXTURE/bin:$PATH" \
		BATS_ARGS_FILE="$TEST_FIXTURE/bats-args" \
		bash "$TEST_SH"
	[ "$status" -eq 0 ]
	[[ "$output" == *"BATS: PASSED"* ]]
	[ "$(sed -n '1p' "$TEST_FIXTURE/bats-args")" = "--recursive" ]
	[ "$(sed -n '2p' "$TEST_FIXTURE/bats-args")" = "$TEST_FIXTURE/tests/scripts" ]
}

@test "test.sh: fails when BATS reports a shell regression failure" {
	make_test_fixture
	run env \
		GIT_DIR="$TEST_FIXTURE/.git" \
		GIT_WORK_TREE="$TEST_FIXTURE" \
		PATH="$TEST_FIXTURE/bin:$PATH" \
		BATS_ARGS_FILE="$TEST_FIXTURE/bats-args" \
		BATS_EXIT_CODE=1 \
		bash "$TEST_SH"
	[ "$status" -ne 0 ]
	[[ "$output" == *"BATS tests failed"* ]]
}

@test "test.sh: fails when no test suite is discovered" {
	TEST_FIXTURE="$(mktemp -d)"
	git -C "$TEST_FIXTURE" init -q
	run env \
		GIT_DIR="$TEST_FIXTURE/.git" \
		GIT_WORK_TREE="$TEST_FIXTURE" \
		bash "$TEST_SH"
	[ "$status" -ne 0 ]
	[[ "$output" == *"no test suite found"* ]]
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
