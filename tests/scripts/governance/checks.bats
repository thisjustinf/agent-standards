#!/usr/bin/env bats
# checks.bats - Tests for .standards/scripts/core/ scripts

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

ARCH_SH="$REPO_ROOT/.standards/scripts/core/arch.sh"
GUARD_SH="$REPO_ROOT/.standards/scripts/core/guard.sh"
PRE_PR_SH="$REPO_ROOT/.standards/scripts/core/pre-pr.sh"
VERIFY_SH="$REPO_ROOT/.standards/scripts/core/verify.sh"
AGENT_GUARD_SH="$REPO_ROOT/.standards/scripts/core/agent-guard.sh"

setup() {
	# Ensure we're in the repo root for scripts that expect it
	cd "$REPO_ROOT"
}

# --- arch.sh ---

@test "arch.sh: has correct shebang" {
	run bash -c "head -1 '$ARCH_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "arch.sh: is executable" {
	[ -x "$ARCH_SH" ]
}

@test "arch.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$ARCH_SH'"
	[ "$status" -eq 0 ]
}

@test "arch.sh: requires fd tool" {
	run bash -c "grep -q 'require_tool fd' '$ARCH_SH'"
	[ "$status" -eq 0 ]
}

@test "arch.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$ARCH_SH'"
	[ "$status" -eq 0 ]
}

@test "arch.sh: checks for policy.toml" {
	run bash -c "grep -q 'policy.toml' '$ARCH_SH'"
	[ "$status" -eq 0 ]
}

@test "arch.sh: checks for TypeScript dependency-cruiser config" {
	run bash -c "grep -q 'dependency-cruiser' '$ARCH_SH'"
	[ "$status" -eq 0 ]
}

@test "arch.sh: checks for Python import-linter config" {
	run bash -c "grep -q 'import-linter' '$ARCH_SH'"
	[ "$status" -eq 0 ]
}

@test "arch.sh: checks for Go depguard config" {
	run bash -c "grep -q 'depguard' '$ARCH_SH'"
	[ "$status" -eq 0 ]
}

@test "arch.sh: checks for Rust cargo-deny config" {
	run bash -c "grep -q 'cargo-deny' '$ARCH_SH'"
	[ "$status" -eq 0 ]
}

# --- guard.sh ---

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

# --- pre-pr.sh ---

@test "pre-pr.sh: has correct shebang" {
	run bash -c "head -1 '$PRE_PR_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "pre-pr.sh: is executable" {
	[ -x "$PRE_PR_SH" ]
}

@test "pre-pr.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: validates branch type prefix" {
	run bash -c "grep -q 'VALID_TYPES' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: rejects PRs from main" {
	run bash -c "grep -q 'Cannot PR from main' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: checks for clean working tree" {
	run bash -c "grep -q 'git diff-index' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: checks for merge commits" {
	run bash -c "grep -q 'Merge' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: calls mise run verify" {
	run bash -c "grep -q 'mise run verify' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: calls mise run test" {
	run bash -c "grep -q 'mise run test' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: conditionally calls mise run verify-int" {
	run bash -c "grep -q 'mise run verify-int' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: calls agent-guard" {
	run bash -c "grep -q 'agent-guard' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: checks for ADR on policy changes" {
	run bash -c "grep -q 'ADR' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

@test "pre-pr.sh: generates evidence block" {
	run bash -c "grep -q 'EVIDENCE' '$PRE_PR_SH'"
	[ "$status" -eq 0 ]
}

# --- verify.sh ---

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

# --- agent-guard.sh ---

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
