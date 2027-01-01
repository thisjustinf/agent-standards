#!/usr/bin/env bats
# docs.bats - Tests for .standards/scripts/docs/docs.sh

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"

DOCS_SH="$REPO_ROOT/.standards/scripts/docs/docs.sh"

setup() {
	cd "$REPO_ROOT"
}

@test "docs.sh: has correct shebang" {
	run bash -c "head -1 '$DOCS_SH'"
	[[ "$output" == "#!/usr/bin/env bash" ]]
}

@test "docs.sh: is executable" {
	[ -x "$DOCS_SH" ]
}

@test "docs.sh: sources output.sh library" {
	run bash -c "grep -q 'scripts/lib/output.sh' '$DOCS_SH'"
	[ "$status" -eq 0 ]
}

@test "docs.sh: requires fd tool" {
	run bash -c "grep -q 'require_tool fd' '$DOCS_SH'"
	[ "$status" -eq 0 ]
}

@test "docs.sh: requires rg tool" {
	run bash -c "grep -q 'require_tool rg' '$DOCS_SH'"
	[ "$status" -eq 0 ]
}

@test "docs.sh: requires oxfmt tool" {
	run bash -c "grep -q 'require_tool oxfmt' '$DOCS_SH'"
	[ "$status" -eq 0 ]
}

@test "docs.sh: exempts generated CHANGELOG from format and lint" {
	run grep -Fq 'Excluding generated CHANGELOG.md from oxfmt and markdownlint' "$DOCS_SH"
	[ "$status" -eq 0 ]
	run grep -Fq 'oxfmt --check "${checked_md_files[@]}"' "$DOCS_SH"
	[ "$status" -eq 0 ]
	run grep -Fq 'markdownlint-cli2 "${lint_args[@]}" "${checked_md_files[@]}"' "$DOCS_SH"
	[ "$status" -eq 0 ]
}

@test "docs.sh: checks for markdownlint-cli2" {
	run bash -c "grep -q 'markdownlint-cli2' '$DOCS_SH'"
	[ "$status" -eq 0 ]
}

@test "docs.sh: checks for lychee link checker" {
	run bash -c "grep -q 'lychee' '$DOCS_SH'"
	[ "$status" -eq 0 ]
}

@test "docs.sh: checks ADR supersession links" {
	run bash -c "grep -q 'adr-check.sh' '$DOCS_SH'"
	[ "$status" -eq 0 ]
}

@test "docs.sh: checks ADR superseded-by links" {
	run bash -c "grep -q '## Superseded by' '$REPO_ROOT/.standards/scripts/docs/adr-check.sh'"
	[ "$status" -eq 0 ]
}

@test "docs.sh: checks mise run task references" {
	run bash -c "grep -q 'mise run' '$DOCS_SH'"
	[ "$status" -eq 0 ]
}
