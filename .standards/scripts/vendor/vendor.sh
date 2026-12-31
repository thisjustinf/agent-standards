#!/usr/bin/env bash

set -euo pipefail

# vendor - Distribute .standards/ payload to a consumer project

# Configuration
PAYLOAD_ROOT="${PAYLOAD_ROOT:-$(dirname "$(dirname "$(dirname "${BASH_SOURCE[0]}")")")}"
ROOT_DIR="${ROOT_DIR:-$(pwd)}"

# ─── Early Validation ─────────────────────────────────────────────────────────

# Validate PAYLOAD_ROOT exists and is a directory (Bug 1-2: Critical)
if [ ! -d "$PAYLOAD_ROOT" ]; then
	echo "FATAL: PAYLOAD_ROOT does not exist or is not a directory: $PAYLOAD_ROOT" >&2
	exit 1
fi

# Validate ROOT_DIR exists
if [ ! -d "$ROOT_DIR" ]; then
	echo "FATAL: ROOT_DIR does not exist: $ROOT_DIR" >&2
	exit 1
fi

# Validate ROOT_DIR is writable (Bug 14: Medium)
if [ ! -w "$ROOT_DIR" ]; then
	echo "FATAL: ROOT_DIR is not writable: $ROOT_DIR" >&2
	exit 1
fi

# Resolve paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STANDARDS_DIR="$(cd "$PAYLOAD_ROOT" && pwd)"
PARENT_ROOT="$(cd "$PAYLOAD_ROOT/.." && pwd)"

# Source shared utilities
# shellcheck disable=SC1091
source "$SCRIPT_DIR/../lib/output.sh"

# ─── Language Detection ───────────────────────────────────────────────────────

# Parse TOML array using Python's tomllib (Bugs 1,4,6,7: High — TOML parsing was fundamentally broken)
# Uses tomllib (Python 3.11+) which handles all TOML edge cases correctly.
parse_toml_array() {
	local file="$1"
	local section="$2"
	local key="$3"
	# tomllib handles multi-value arrays, escaped quotes, comments, whitespace, bleed-over correctly
	python3 -c "
import tomllib, sys
with open(sys.argv[1], 'rb') as f:
    data = tomllib.load(f)
section = sys.argv[2]
key = sys.argv[3]
if section in data and key in data[section]:
    val = data[section][key]
    if isinstance(val, list):
        print(','.join(str(v) for v in val))
    sys.exit(0 if val else 1)
sys.exit(1)
" "$file" "$section" "$key" 2>/dev/null
}

detect_languages() {
	local lang_list=""

	# Check for explicit override in standards.toml (consumer project)
	if [ -f "$ROOT_DIR/standards.toml" ]; then
		explicit_langs=$(parse_toml_array "$ROOT_DIR/standards.toml" "languages" "languages") || true
		if [ -n "$explicit_langs" ]; then
			echo "$explicit_langs"
			return
		fi
	fi

	# Auto-detect from project files
	local indicators=(
		"package.json:js"
		"Cargo.toml:rust"
		"go.mod:go"
		"pyproject.toml:python"
		"mix.exs:elixir"
		"build.gradle.kts:java"
	)

	for indicator in "${indicators[@]}"; do
		local file="${indicator%%:*}"
		local lang="${indicator##*:}"
		if [ -f "$ROOT_DIR/$file" ]; then
			if [ -n "$lang_list" ]; then
				lang_list="$lang_list,$lang"
			else
				lang_list="$lang"
			fi
		fi
	done

	if [ -z "$lang_list" ]; then
		echo "WARNING: no language indicators found (package.json, Cargo.toml, go.mod, pyproject.toml, mix.exs, build.gradle.kts)" >&2
		echo "  Explicit languages in standards.toml [languages] = [\"ts\"] or run with LANGUAGES=ts" >&2
	fi

	echo "$lang_list"
}

# ─── Manifest ─────────────────────────────────────────────────────────────────

MANIFEST=()

add_manifest() {
	local rel_path="$1" origin="$2" lang="$3" origin_type="${4:-}" dest_path="${5:-}"
	MANIFEST+=("$rel_path|$origin|$lang|$origin_type|$dest_path")
}

# Config files (language-filtered)
add_manifest "configs/ts/dependency-cruiser.js" "config" "js" "" "dependency-cruiser.config.js"
add_manifest "standards.toml" "config" ""

# GitHub CI workflows and config
add_manifest ".github/workflows/verify.yml" "ci" ""
add_manifest ".github/workflows/release-please.yml" "ci" ""
add_manifest ".github/pull_request_template.md" "ci" ""
add_manifest ".github/allowed_signers" "ci" ""
add_manifest ".github/dependabot.yml" "ci" ""

# Skills (always distributed; origin_type empty, dest_path in field 5)
add_manifest "skills/incident-postmortem/SKILL.md" "skills" "" "" ".agents/skills/incident-postmortem/SKILL.md"
add_manifest "skills/pr-author/SKILL.md" "skills" "" "" ".agents/skills/pr-author/SKILL.md"
add_manifest "skills/runtime-triage/SKILL.md" "skills" "" "" ".agents/skills/runtime-triage/SKILL.md"
add_manifest "skills/spec-to-slices/SKILL.md" "skills" "" "" ".agents/skills/spec-to-slices/SKILL.md"
add_manifest "skills/adr-author/SKILL.md" "skills" "" "" ".agents/skills/adr-author/SKILL.md"
add_manifest "skills/diff-audit/SKILL.md" "skills" "" "" ".agents/skills/diff-audit/SKILL.md"
add_manifest "skills/perf-bisect/SKILL.md" "skills" "" "" ".agents/skills/perf-bisect/SKILL.md"

# Root-level items (from parent repo)
add_manifest "AGENTS.md" "root" "" "parent"
add_manifest "REVIEW.md" "root" "" "parent"

# ADRs (from parent repo docs/adr/)
add_manifest "docs/adr/0000-template.md" "docs" "" "parent"
add_manifest "docs/adr/0001-trunk-based-delivery.md" "docs" "" "parent"
add_manifest "docs/adr/0002-standards-payload-and-pinning.md" "docs" "" "parent"
add_manifest "docs/adr/0003-mise-task-contract.md" "docs" "" "parent"
add_manifest "docs/adr/0004-fail-closed-no-weakening.md" "docs" "" "parent"
add_manifest "docs/adr/0005-language-neutral-architecture-policy.md" "docs" "" "parent"
add_manifest "docs/adr/0006-antipattern-rules-and-pinning.md" "docs" "" "parent"
add_manifest "docs/adr/0007-release-tooling.md" "docs" "" "parent"
add_manifest "docs/adr/0008-standards-consolidation.md" "docs" "" "parent"
add_manifest "docs/adr/0009-shell-test-framework.md" "docs" "" "parent"

# ─── Distribution ─────────────────────────────────────────────────────────────

# Detect languages
LANGUAGES="${LANGUAGES:-$(detect_languages)}"

echo "=== vendor: distributing .standards payload ==="
echo "  PAYLOAD_ROOT=$STANDARDS_DIR"
echo "  ROOT_DIR=$ROOT_DIR"
echo "  LANGUAGES=$LANGUAGES"

# Process manifest
for entry in "${MANIFEST[@]}"; do
	IFS='|' read -r rel_path origin lang origin_type dest_path <<<"$entry"

	# Skip config files that don't match detected languages
	if [ "$origin" = "config" ] && [ -n "$lang" ]; then
		local_found=false
		IFS=',' read -ra lang_arr <<<"$LANGUAGES"
		for detected_lang in "${lang_arr[@]}"; do
			# "ts" and "typescript" both match "js" configs
			if [ "$detected_lang" = "$lang" ] ||
				{ [ "$lang" = "js" ] && { [ "$detected_lang" = "ts" ] || [ "$detected_lang" = "typescript" ]; }; }; then
				local_found=true
				break
			fi
		done
		if [ "$local_found" = false ]; then
			continue
		fi
	fi

	# Determine source path
	src_file=""
	if [ "$origin_type" = "parent" ]; then
		src_file="$PARENT_ROOT/$rel_path"
	else
		src_file="$STANDARDS_DIR/$rel_path"
	fi

	# Determine destination path (field 5 = dest override, defaults to rel_path)
	dest_file="$ROOT_DIR/${dest_path:-$rel_path}"

	# Handle directory creation for nested paths
	dest_dir="$(dirname "$dest_file")"
	if [ ! -d "$dest_dir" ]; then
		echo "  [mkdir] $dest_dir"
		mkdir -p "$dest_dir"
	fi

	# Skip existing files (idempotency)
	if [ -f "$dest_file" ]; then
		echo "  [skip] $rel_path (already exists)"
		continue
	fi

	# Copy file
	if [ -f "$src_file" ]; then
		if ! cp "$src_file" "$dest_file"; then
			echo "FATAL: failed to copy $src_file -> $dest_file" >&2
			exit 1
		fi
		echo "  [copy] $rel_path"
	else
		echo "  [warn] $rel_path (source not found at $src_file)" >&2
	fi
done

# Ensure .gitignore exists with required entries
gitignore="$ROOT_DIR/.gitignore"
gitignore_entries=(
	".standards/"
	".agents/"
	".mise/"
)

if [ -f "$gitignore" ]; then
	for entry in "${gitignore_entries[@]}"; do
		# Only check if it's a regular file (Bug 16: Medium — grep on directory)
		if [ ! -f "$gitignore" ]; then
			echo "FATAL: .gitignore is not a regular file: $gitignore" >&2
			exit 1
		fi
		if ! rg -qF -- "$entry" "$gitignore" 2>/dev/null; then
			# Ensure file ends with newline before appending (Bug 8: High — trailing newline)
			if [ -s "$gitignore" ]; then
				last_char=$(
					tail -c 1 "$gitignore"
					printf '.'
				)
				if [ "$last_char" != $'\n.' ]; then
					printf '\n' >>"$gitignore"
				fi
			fi
			echo "$entry" >>"$gitignore"
			echo "  [gitignore] added $entry"
		fi
	done
else
	printf '%s\n' "${gitignore_entries[@]}" >"$gitignore"
	echo "  [gitignore] created with entries: ${gitignore_entries[*]}"
fi

echo "=== vendor complete ==="
