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

@test "arch.sh: sources nested project discovery helper" {
	run bash -c "grep -q 'scripts/lib/projects.sh' '$ARCH_SH'"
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

@test "arch.sh: executes adapters from nested Go and TypeScript roots" {
	local fixture
	fixture="$(mktemp -d)"
	mkdir -p "$fixture/bin" "$fixture/web/src" "$fixture/internal/run/domain"
	git -C "$fixture" init -q
	printf 'module example.test/controlplane\n\ngo 1.23\n' >"$fixture/go.mod"
	printf '{}\n' >"$fixture/web/tsconfig.json"
	cat >"$fixture/bin/depcruise" <<'MOCK'
#!/usr/bin/env bash
printf 'ts|%s|%s\n' "$PWD" "$*" >>"$ADAPTER_LOG"
MOCK
	cat >"$fixture/bin/golangci-lint" <<'MOCK'
#!/usr/bin/env bash
printf 'go|%s|%s\n' "$PWD" "$*" >>"$ADAPTER_LOG"
MOCK
	chmod +x "$fixture/bin/depcruise" "$fixture/bin/golangci-lint"

	run env \
		GIT_DIR="$fixture/.git" \
		GIT_WORK_TREE="$fixture" \
		STANDARDS_DIR="$REPO_ROOT/.standards" \
		ADAPTER_LOG="$fixture/adapters.log" \
		PATH="$fixture/bin:$PATH" \
		bash "$ARCH_SH"
	[ "$status" -eq 0 ]
	grep -Fq "ts|$fixture/web|--config $REPO_ROOT/.standards/configs/ts/dependency-cruiser.js src" "$fixture/adapters.log"
	grep -Fq "go|$fixture|run --config $REPO_ROOT/.standards/configs/go/depguard.yaml ./..." "$fixture/adapters.log"
	rm -rf "$fixture"
}

@test "arch.sh: rejects forbidden package directory segments" {
	local fixture
	fixture="$(mktemp -d)"
	mkdir -p "$fixture/internal/utils"
	git -C "$fixture" init -q

	run env \
		GIT_DIR="$fixture/.git" \
		GIT_WORK_TREE="$fixture" \
		STANDARDS_DIR="$REPO_ROOT/.standards" \
		bash "$ARCH_SH"
	[ "$status" -ne 0 ]
	[[ "$output" == *"forbidden package/path segment 'utils'"* ]]
	rm -rf "$fixture"
}
