#!/usr/bin/env bats
# verify.bats - Tests for .standards/scripts/core/verify.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

VERIFY_SH="$REPO_ROOT/.standards/scripts/core/verify.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "verify.sh: has correct shebang" {
	run bash -c "head -1 '$VERIFY_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "verify.sh: is executable" {
	[ -x "$VERIFY_SH" ]
}

@test "verify.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: requires fd tool" {
	run bash -c "grep -q 'require_tool fd' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: checks shellformat with shfmt" {
	run bash -c "grep -q 'shfmt' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: checks shellcheck" {
	run bash -c "grep -q 'shellcheck' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: checks pnpm lockfile freshness" {
	run bash -c "grep -q 'pnpm' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: checks uv lockfile freshness" {
	run bash -c "grep -q 'uv lock' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: runs tsc --noEmit for TypeScript" {
	run bash -c "grep -q 'tsc --noEmit' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: runs ruff format/check for Python" {
	run bash -c "grep -q 'ruff' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: calls arch.sh" {
	run bash -c "grep -q 'arch.sh' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: calls guard.sh" {
	run bash -c "grep -q 'guard.sh' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}

@test "verify.sh: checks structural repo files" {
	run bash -c "grep -q 'AGENTS.md' '$VERIFY_SH' && grep -q 'REVIEW.md' '$VERIFY_SH' && grep -q 'verify.yml' '$VERIFY_SH'"
	[ "$status" -eq 0 ]
}
