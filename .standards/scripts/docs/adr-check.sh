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

	target="$(awk '/^## Supersedes$/{getline; sub(/^[[:space:]]+/, ""); print; exit}' "$adr")"
	if [ -n "$target" ] && [ "$target" != "none" ]; then
		target_path="$ADR_DIR/${target}.md"
		if [ ! -f "$target_path" ]; then
			echo "FATAL: $stem supersedes unknown ADR $target"
			exit 1
		fi
		if ! awk -v expected="$stem" '/^## Superseded by$/{getline; if ($0 == expected) found=1} END{exit !found}' "$target_path"; then
			echo "FATAL: $target must reciprocally list $stem under 'Superseded by'"
			exit 1
		fi
	fi

	target="$(awk '/^## Superseded by$/{getline; sub(/^[[:space:]]+/, ""); print; exit}' "$adr")"
	if [ -n "$target" ] && [ "$target" != "none" ]; then
		target_path="$ADR_DIR/${target}.md"
		if [ ! -f "$target_path" ]; then
			echo "FATAL: $stem is superseded by unknown ADR $target"
			exit 1
		fi
		if ! awk -v expected="$stem" '/^## Supersedes$/{getline; if ($0 == expected) found=1} END{exit !found}' "$target_path"; then
			echo "FATAL: $target must reciprocally list $stem under 'Supersedes'"
			exit 1
		fi
	fi
	expected_number=$((expected_number + 1))
done < <(find "$ADR_DIR" -maxdepth 1 -type f -name '*.md' | sort)

echo "ADR structure and numbering: OK"
