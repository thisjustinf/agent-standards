#!/usr/bin/env bats
# test-sh.bats - Tests for .standards/scripts/core/test.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

TEST_SH="$REPO_ROOT/.standards/scripts/core/test.sh"
PROJECTS_SH="$REPO_ROOT/.standards/scripts/lib/projects.sh"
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

@test "test.sh: runs pytest for Python projects with test files" {
	run bash -c "grep -q 'pytest' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "test.sh: runs configured JavaScript test scripts with the detected package manager" {
	run bash -c "grep -q 'node_package_manager' '$TEST_SH' && grep -q 'run test' '$TEST_SH'"
	[ "$status" -eq 0 ]
}

@test "project discovery handles paths with spaces without requiring sort -z" {
	TEST_FIXTURE="$(mktemp -d)"
	mkdir -p "$TEST_FIXTURE/bin" "$TEST_FIXTURE/project with spaces"
	printf '{}\n' >"$TEST_FIXTURE/project with spaces/package.json"
	cat >"$TEST_FIXTURE/bin/sort" <<'SORT'
#!/usr/bin/env bash
echo "unexpected sort invocation" >&2
exit 127
SORT
	chmod +x "$TEST_FIXTURE/bin/sort"

	run env \
		PATH="$TEST_FIXTURE/bin:$PATH" \
		bash -c '
			source "$1"
			while IFS= read -r -d "" file; do
				printf "%s\n" "$file"
			done < <(find_project_files "$2" package.json)
		' _ "$PROJECTS_SH" "$TEST_FIXTURE"
	[ "$status" -eq 0 ]
	[ "$output" = "$TEST_FIXTURE/project with spaces/package.json" ]
}

@test "test.sh: discovers and runs nested Go and pnpm workspace tests" {
	TEST_FIXTURE="$(mktemp -d)"
	mkdir -p "$TEST_FIXTURE/web" "$TEST_FIXTURE/bin"
	git -C "$TEST_FIXTURE" init -q
	printf 'module example.test/controlplane\n\ngo 1.23\n' >"$TEST_FIXTURE/go.mod"
	printf 'lockfileVersion: 9\n' >"$TEST_FIXTURE/web/pnpm-lock.yaml"
	cat >"$TEST_FIXTURE/web/package.json" <<'JSON'
{
  "name": "operator-console",
  "scripts": {
    "test": "vitest run"
  }
}
JSON
	for command_name in go pnpm; do
		cat >"$TEST_FIXTURE/bin/$command_name" <<'MOCK'
#!/usr/bin/env bash
printf '%s|%s\n' "$PWD" "$*" >>"$COMMAND_LOG"
MOCK
		chmod +x "$TEST_FIXTURE/bin/$command_name"
	done

	run env \
		GIT_DIR="$TEST_FIXTURE/.git" \
		GIT_WORK_TREE="$TEST_FIXTURE" \
		PATH="$TEST_FIXTURE/bin:$PATH" \
		COMMAND_LOG="$TEST_FIXTURE/commands.log" \
		bash "$TEST_SH"
	[ "$status" -eq 0 ]
	grep -Fq "$TEST_FIXTURE|test ./..." "$TEST_FIXTURE/commands.log"
	grep -Fq "$TEST_FIXTURE/web|run test" "$TEST_FIXTURE/commands.log"
}

@test "test.sh: runs cargo test for Rust projects" {
	run bash -c "grep -q 'cargo test' '$TEST_SH'"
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
