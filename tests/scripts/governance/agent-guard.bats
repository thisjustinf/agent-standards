#!/usr/bin/env bats
# agent-guard.bats - Tests for .standards/scripts/core/agent-guard.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

AGENT_GUARD_SH="$REPO_ROOT/.standards/scripts/core/agent-guard.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "agent-guard.sh: has correct shebang" {
	run bash -c "head -1 '$AGENT_GUARD_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "agent-guard.sh: is executable" {
	[ -x "$AGENT_GUARD_SH" ]
}

@test "agent-guard.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "agent-guard.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "agent-guard.sh: creates .agent-receipts directory" {
	run bash -c "grep -q 'agent-receipts' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "agent-guard.sh: generates JSON receipt" {
	run bash -c "grep -q 'receipt.json' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "agent-guard.sh: generates Markdown receipt" {
	run bash -c "grep -q 'receipt.md' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "agent-guard.sh: records suppressed rules with ADR check" {
	run bash -c "grep -q 'ADR' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "agent-guard.sh: records test seed" {
	run bash -c "grep -q 'test_seed' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "agent-guard.sh: records touched files" {
	run bash -c "grep -q 'touched_files' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}

@test "agent-guard.sh: records checks_run array" {
	run bash -c "grep -q 'checks_run' '$AGENT_GUARD_SH'"
	[ "$status" -eq 0 ]
}
