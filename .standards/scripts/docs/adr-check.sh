#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
ADR_DIR="$ROOT_DIR/docs/adr"
if [ ! -d "$ADR_DIR" ]; then
	echo "! No docs/adr/ directory found"
	exit 0
fi

echo "-> Checking ADR numbering, required fields, and reciprocal supersession..."
expected_number=1

adr_section_value() {
	local adr="$1"
	local heading="$2"
	awk -v heading="$heading" '
		$0 == heading { in_section=1; next }
		in_section && /^## / { exit }
		in_section && NF { sub(/^[[:space:]]+/, ""); print; exit }
	' "$adr"
}

while IFS= read -r adr; do
	stem="$(basename "$adr" .md)"
	[ "$stem" = "0000-template" ] && continue
	number="${stem%%-*}"
	if ! [[ "$number" =~ ^[0-9]{4}$ ]] || [ "$number" -ne "$expected_number" ]; then
		echo "FATAL: ADR numbering must be contiguous, four-digit, and monotonic; expected $(printf '%04d' "$expected_number"), found $stem"
		exit 1
	fi

	for field in Status Scope Context Decision Consequences Supersedes "Superseded by"; do
		if [ "$field" = "Status" ]; then
			has_field=$(rg -q '^## Status(:|$)' "$adr" && echo yes || echo no)
		else
			has_field=$(rg -q "^## ${field}$" "$adr" && echo yes || echo no)
		fi
		if [ "$has_field" != "yes" ]; then
			echo "FATAL: $stem is missing required '## $field' section"
			exit 1
		fi
	done

	target="$(adr_section_value "$adr" "## Supersedes")"
	if [ -n "$target" ] && [ "$target" != "none" ]; then
		target_path="$ADR_DIR/${target}.md"
		if [ ! -f "$target_path" ]; then
			echo "FATAL: $stem supersedes unknown ADR $target"
			exit 1
		fi
		if [ "$(adr_section_value "$target_path" "## Superseded by")" != "$stem" ]; then
			echo "FATAL: $target must reciprocally list $stem under 'Superseded by'"
			exit 1
		fi
	fi

	target="$(adr_section_value "$adr" "## Superseded by")"
	if [ -n "$target" ] && [ "$target" != "none" ]; then
		target_path="$ADR_DIR/${target}.md"
		if [ ! -f "$target_path" ]; then
			echo "FATAL: $stem is superseded by unknown ADR $target"
			exit 1
		fi
		if [ "$(adr_section_value "$target_path" "## Supersedes")" != "$stem" ]; then
			echo "FATAL: $target must reciprocally list $stem under 'Supersedes'"
			exit 1
		fi
	fi
	expected_number=$((expected_number + 1))
done < <(find "$ADR_DIR" -maxdepth 1 -type f -name '*.md' | sort)

echo "ADR structure and numbering: OK"
