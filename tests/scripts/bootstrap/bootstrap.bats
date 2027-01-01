#!/usr/bin/env bats
# bootstrap.bats - Tests for .standards/scripts/bootstrap/bootstrap.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

BOOTSTRAP_SH="$REPO_ROOT/.standards/scripts/bootstrap/bootstrap.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "bootstrap.sh: has correct shebang" {
	run bash -c "head -1 '$BOOTSTRAP_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "bootstrap.sh: is executable" {
	[ -x "$BOOTSTRAP_SH" ]
}

@test "bootstrap.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: checks for mise.toml" {
	run bash -c "grep -q 'mise.toml' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: checks for task-pins.toml" {
	run bash -c "grep -q 'task-pins.toml' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: checks for standards.toml" {
	run bash -c "grep -q 'standards.toml' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: checks for arch/policy.toml" {
	run bash -c "grep -q 'arch/policy.toml' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: runs git submodule update" {
	run bash -c "grep -q 'submodule update' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: runs mise install" {
	run bash -c "grep -q 'mise install' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: copies payload to STANDARDS_DIR" {
	run bash -c "grep -q 'cp -a' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: checks for STANDARDS_DIR existence" {
	run bash -c "grep -q '! -d' '$BOOTSTRAP_SH'"
	[ "$status" -eq 0 ]
}

@test "bootstrap.sh: installs skills without replacing consumer-owned skills" {
	local fixture
	fixture="$(mktemp -d)"
	mkdir -p "$fixture/.agents/skills/adr-author"
	printf 'consumer version\n' >"$fixture/.agents/skills/adr-author/SKILL.md"
	git -C "$fixture" init -q

	run env \
		GIT_DIR="$fixture/.git" \
		GIT_WORK_TREE="$fixture" \
		STANDARDS_DIR="$REPO_ROOT/.standards" \
		bash "$BOOTSTRAP_SH"
	[ "$status" -eq 0 ]
	[ "$(cat "$fixture/.agents/skills/adr-author/SKILL.md")" = "consumer version" ]
	[ -f "$fixture/.agents/skills/spec-to-slices/SKILL.md" ]
	rm -rf "$fixture"
}
