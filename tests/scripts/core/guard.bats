#!/usr/bin/env bats
# guard.bats - Tests for .standards/scripts/core/guard.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

GUARD_SH="$REPO_ROOT/.standards/scripts/core/guard.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "guard.sh: has correct shebang" {
	run bash -c "head -1 '$GUARD_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "guard.sh: is executable" {
	[ -x "$GUARD_SH" ]
}

@test "guard.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: requires fd tool" {
	run bash -c "grep -q 'require_tool fd' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: requires ast-grep tool" {
	run bash -c "grep -q 'require_tool ast-grep' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: requires betterleaks tool" {
	run bash -c "grep -q 'require_tool betterleaks' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: checks for @ts-ignore suppression" {
	run bash -c "grep -q '@ts-ignore' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: checks for # type: ignore in Python" {
	run bash -c "grep -q '# type: ignore' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: checks for shellcheck disable without ADR" {
	run bash -c "grep -q 'shellcheck disable' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: checks for test retry configurations" {
	run bash -c "grep -qi 'retry\|flaky' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: checks quarantine lane metadata" {
	run bash -c "grep -q 'quarantine' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "guard.sh: checks for ambient clock usage" {
	run bash -c "grep -q 'Date.now\|new Date' '$GUARD_SH'"
	[ "$status" -eq 0 ]
}
