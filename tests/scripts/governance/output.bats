#!/usr/bin/env bats
# output.bats - Tests for .standards/scripts/lib/output.sh

# Resolve paths
SCRIPT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
OUTPUT_SH="$REPO_ROOT/.standards/scripts/lib/output.sh"

setup() {
	# Source the output library
	# shellcheck source=/dev/null
	source "$OUTPUT_SH"
}

# --- require_tool ---

@test "require_tool succeeds when tool is available" {
	# 'bash' is always available
	run bash -c "source '$OUTPUT_SH' && require_tool bash 'test reason'"
	[ "$status" -eq 0 ]
}

@test "require_tool exits non-zero when tool is missing" {
	# Use a deliberately non-existent tool name
	run bash -c "source '$OUTPUT_SH' && require_tool '__bats_nonexistent_tool_xyz__' 'test reason'" 2>&1
	[ "$status" -ne 0 ]
	[[ "$output" == *"FATAL: __bats_nonexistent_tool_xyz__ not installed"* ]]
}

# --- show_trimmed_file ---

@test "show_trimmed_file outputs full content for short files" {
	local tmpfile
	tmpfile=$(mktemp)
	printf '%s\n' "line1" "line2" "line3" >"$tmpfile"

	run bash -c "source '$OUTPUT_SH' && show_trimmed_file '$tmpfile'"
	[ "$status" -eq 0 ]
	[[ "$output" == *"line1"* ]]
	[[ "$output" == *"line2"* ]]
	[[ "$output" == *"line3"* ]]

	# Should NOT contain an omission notice (file is short)
	[[ "$output" != *"lines omitted"* ]]

	rm -f "$tmpfile"
}

@test "show_trimmed_file trims and shows omission notice for long files" {
	local tmpfile
	tmpfile=$(mktemp)
	# Write 50 lines (more than default head+tail = 40)
	for i in $(seq 1 50); do
		echo "line $i"
	done >"$tmpfile"

	run bash -c "source '$OUTPUT_SH' && show_trimmed_file '$tmpfile'"
	[ "$status" -eq 0 ]
	[[ "$output" == *"line 1"* ]]
	[[ "$output" == *"line 50"* ]]
	# Should contain omission notice
	[[ "$output" == *"lines omitted"* ]]
	[[ "$output" == *"10 lines omitted"* ]]

	rm -f "$tmpfile"
}

@test "show_trimmed_file respects custom head/tail parameters" {
	local tmpfile
	tmpfile=$(mktemp)
	for i in $(seq 1 50); do
		echo "line $i"
	done >"$tmpfile"

	run bash -c "source '$OUTPUT_SH' && show_trimmed_file '$tmpfile' 5 5"
	[ "$status" -eq 0 ]
	[[ "$output" == *"line 50"* ]]
	# Should show 5 head + 5 tail = 10 lines shown, 40 omitted
	[[ "$output" == *"(40 lines omitted"* ]]

	rm -f "$tmpfile"
}

# --- trim_text ---

@test "trim_text outputs full content for short text" {
	local short_text="line1
line2
line3"

	run bash -c "source '$OUTPUT_SH' && trim_text '$short_text'"
	[ "$status" -eq 0 ]
	[[ "$output" == *"line1"* ]]
	[[ "$output" == *"line3"* ]]
	[[ "$output" != *"lines omitted"* ]]
}

@test "trim_text trims long text appropriately" {
	local tmpfile
	tmpfile=$(mktemp)
	for i in $(seq 1 50); do
		echo "line $i"
	done >"$tmpfile"

	run bash -c "source '$OUTPUT_SH' && trim_text \"\$(cat '$tmpfile')\""
	[ "$status" -eq 0 ]
	[[ "$output" == *"line 1"* ]]
	[[ "$output" == *"line 50"* ]]
	[[ "$output" == *"lines omitted"* ]]

	rm -f "$tmpfile"
}

@test "trim_text respects custom head/tail via TRIM_HEAD_LINES/TRIM_TAIL_LINES" {
	local tmpfile
	tmpfile=$(mktemp)
	for i in $(seq 1 50); do
		echo "line $i"
	done >"$tmpfile"

	run bash -c "export TRIM_HEAD_LINES=3 TRIM_TAIL_LINES=3; source '$OUTPUT_SH' && trim_text \"\$(cat '$tmpfile')\""
	[ "$status" -eq 0 ]
	# With 3+3=6 lines shown, 44 omitted
	[[ "$output" == *"44 lines omitted"* ]]

	rm -f "$tmpfile"
}
