#!/usr/bin/env bats

SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
ADR_CHECK_SH="$REPO_ROOT/.standards/scripts/docs/adr-check.sh"
FIXTURE=""

setup() {
	FIXTURE="$(mktemp -d)"
	mkdir -p "$FIXTURE/docs/adr"
	git -C "$FIXTURE" init -q
}

teardown() {
	if [ -n "$FIXTURE" ]; then
		rm -rf "$FIXTURE"
	fi
}

write_adr() {
	local path="$1"
	local title="$2"
	local supersedes="$3"
	local superseded_by="$4"
	cat >"$path" <<EOF
# $title

## Status: Accepted

## Scope
Test scope.

## Context
Test context.

## Decision
Test decision.

## Consequences
Test consequences.

## Supersedes

$supersedes

## Superseded by

$superseded_by
EOF
}

@test "adr-check accepts contiguous numbered ADRs with reciprocal supersession" {
	write_adr "$FIXTURE/docs/adr/0001-first.md" "0001-first" none 0002-second
	write_adr "$FIXTURE/docs/adr/0002-second.md" "0002-second" 0001-first none

	run env GIT_DIR="$FIXTURE/.git" GIT_WORK_TREE="$FIXTURE" bash "$ADR_CHECK_SH"
	[ "$status" -eq 0 ]
	[[ "$output" == *"ADR structure and numbering: OK"* ]]
}

@test "adr-check rejects skipped ADR numbers" {
	write_adr "$FIXTURE/docs/adr/0002-second.md" "0002-second" none none

	run env GIT_DIR="$FIXTURE/.git" GIT_WORK_TREE="$FIXTURE" bash "$ADR_CHECK_SH"
	[ "$status" -ne 0 ]
	[[ "$output" == *"expected 0001"* ]]
}

@test "adr-check rejects missing Scope" {
	cat >"$FIXTURE/docs/adr/0001-first.md" <<'ADR'
# 0001-first
## Status: Accepted
## Context
## Decision
## Consequences
## Supersedes
none
## Superseded by
none
ADR

	run env GIT_DIR="$FIXTURE/.git" GIT_WORK_TREE="$FIXTURE" bash "$ADR_CHECK_SH"
	[ "$status" -ne 0 ]
	[[ "$output" == *"missing required '## Scope' section"* ]]
}

@test "adr-check rejects a missing reciprocal supersession link" {
	write_adr "$FIXTURE/docs/adr/0001-first.md" "0001-first" none none
	write_adr "$FIXTURE/docs/adr/0002-second.md" "0002-second" 0001-first none

	run env GIT_DIR="$FIXTURE/.git" GIT_WORK_TREE="$FIXTURE" bash "$ADR_CHECK_SH"
	[ "$status" -ne 0 ]
	[[ "$output" == *"must reciprocally list 0002-second"* ]]
}

@test "adr-check rejects an unknown supersession target after a blank line" {
	write_adr "$FIXTURE/docs/adr/0001-first.md" "0001-first" 0099-missing none

	run env GIT_DIR="$FIXTURE/.git" GIT_WORK_TREE="$FIXTURE" bash "$ADR_CHECK_SH"
	[ "$status" -ne 0 ]
	[[ "$output" == *"supersedes unknown ADR 0099-missing"* ]]
}
