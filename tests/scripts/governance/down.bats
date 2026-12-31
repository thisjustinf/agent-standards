#!/usr/bin/env bats
# down.bats - Tests for .standards/scripts/infra/down.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

DOWN_SH="$REPO_ROOT/.standards/scripts/infra/down.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "down.sh: has correct shebang" {
	run bash -c "head -1 '$DOWN_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "down.sh: is executable" {
	[ -x "$DOWN_SH" ]
}

@test "down.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$DOWN_SH'"
	[ "$status" -eq 0 ]
}

@test "down.sh: checks for Docker availability" {
	run bash -c "grep -q 'command -v docker' '$DOWN_SH'"
	[ "$status" -eq 0 ]
}

@test "down.sh: checks for docker compose" {
	run bash -c "grep -q 'docker compose' '$DOWN_SH'"
	[ "$status" -eq 0 ]
}

@test "down.sh: runs docker compose down" {
	run bash -c "grep -q 'compose down' '$DOWN_SH'"
	[ "$status" -eq 0 ]
}

@test "down.sh: removes volumes" {
	run bash -c "grep -q 'down --volumes' '$DOWN_SH'"
	[ "$status" -eq 0 ]
}

@test "down.sh: shows output on failure" {
	run bash -c "grep -q 'show_trimmed_file' '$DOWN_SH'"
	[ "$status" -eq 0 ]
}

@test "down.sh: is idempotent (exits 0 on failure)" {
	run bash -c "grep -q 'exiting 0' '$DOWN_SH'"
	[ "$status" -eq 0 ]
}
