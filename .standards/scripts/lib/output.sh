#!/usr/bin/env bash

# output - Shared CLI output trimming and tool checks for standards scripts

TRIM_HEAD_LINES="${TRIM_HEAD_LINES:-20}"
TRIM_TAIL_LINES="${TRIM_TAIL_LINES:-20}"

require_tool() {
	local tool="$1"
	local reason="$2"
	if ! command -v "$tool" >/dev/null 2>&1; then
		echo "FATAL: $tool not installed; $reason (run via mise)" >&2
		exit 1
	fi
}

show_trimmed_file() {
	local file="$1"
	local head_n="${2:-$TRIM_HEAD_LINES}"
	local tail_n="${3:-$TRIM_TAIL_LINES}"
	local total
	total="$(wc -l <"$file" | tr -d ' ')"
	if [ "$total" -le $((head_n + tail_n)) ]; then
		cat "$file"
		return 0
	fi
	head -n "$head_n" "$file"
	echo "... ($((total - head_n - tail_n)) lines omitted; showing first $head_n and last $tail_n of $total)"
	tail -n "$tail_n" "$file"
}

trim_text() {
	local text="$1"
	local head_n="${2:-$TRIM_HEAD_LINES}"
	local tail_n="${3:-$TRIM_TAIL_LINES}"
	local tmp
	tmp="$(mktemp)"
	printf '%s\n' "$text" >"$tmp"
	show_trimmed_file "$tmp" "$head_n" "$tail_n"
	rm -f "$tmp"
}
