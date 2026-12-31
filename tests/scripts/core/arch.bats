#!/usr/bin/env bats
# arch.bats - Tests for .standards/scripts/core/arch.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

ARCH_SH="$REPO_ROOT/.standards/scripts/core/arch.sh"

setup() {
	cd "$REPO_ROOT"
}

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
