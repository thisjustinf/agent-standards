#!/usr/bin/env bats
# up.bats - Tests for .standards/scripts/infra/up.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

UP_SH="$REPO_ROOT/.standards/scripts/infra/up.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "up.sh: has correct shebang" {
	run bash -c "head -1 '$UP_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "up.sh: is executable" {
	[ -x "$UP_SH" ]
}

@test "up.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: checks for Docker availability" {
	run bash -c "grep -q 'command -v docker' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: checks for docker compose" {
	run bash -c "grep -q 'docker compose' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: reads project_name from standards.toml" {
	run bash -c "grep -q 'project_name' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: runs docker compose up" {
	run bash -c "grep -q 'compose up' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: waits for healthchecks" {
	run bash -c "grep -q 'healthy' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: checks health with compose ps" {
	run bash -c "grep -q 'COMPOSE_CMD ps' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: has healthcheck timeout" {
	run bash -c "grep -q 'MAX_WAIT' '$UP_SH'"
	[ "$status" -eq 0 ]
}

@test "up.sh: trims output on timeout" {
	run bash -c "grep -q 'trim_text' '$UP_SH'"
	[ "$status" -eq 0 ]
}
