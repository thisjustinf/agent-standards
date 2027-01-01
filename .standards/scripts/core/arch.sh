#!/usr/bin/env bash

# arch - Run architecture policy checks against every detected project.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/../../.." && pwd) )"
SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
PAYLOAD_ROOT="$(cd "$(dirname "$SCRIPT_REAL")/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/projects.sh"

if [ -z "${STANDARDS_DIR:-}" ]; then
	if [ -d "$ROOT_DIR/.standards/arch" ]; then
		STANDARDS_DIR="$ROOT_DIR/.standards"
	else
		STANDARDS_DIR="$ROOT_DIR/standards"
	fi
fi
STANDARDS_DIR="$(cd "$STANDARDS_DIR" && pwd)"

echo "=== arch: policy checks ==="
require_tool rg "arch reads policy and detects configured projects"

if [ ! -f "$STANDARDS_DIR/arch/policy.toml" ]; then
	echo "FATAL: $STANDARDS_DIR/arch/policy.toml missing"
	exit 1
fi

FORBIDDEN_SEGMENTS=$(rg -i '^forbidden_segments[[:space:]]*=' "$STANDARDS_DIR/arch/policy.toml" | sed 's/.*=//' | tr -d " []\"'" || echo "")
echo "Forbidden segments: $FORBIDDEN_SEGMENTS"

IFS=',' read -r -a forbidden_segments <<<"$FORBIDDEN_SEGMENTS"
for segment in "${forbidden_segments[@]}"; do
	[ -n "$segment" ] || continue
	if forbidden_path=$(find "$ROOT_DIR" \
		\( -type d \( -name .git -o -name .standards -o -name node_modules -o -name vendor -o -name target -o -name dist -o -name build -o -name .venv -o -name deps -o -name _build \) -prune \) -o \
		\( -type d -iname "$segment" -print -quit \) | head -n 1) && [ -n "$forbidden_path" ]; then
		echo "FATAL: forbidden package/path segment '$segment' at ${forbidden_path#"$ROOT_DIR"/}; rename it or change the policy through ADR review"
		exit 1
	fi
done

# TypeScript projects are rooted at their tsconfig, not necessarily repository root.
while IFS= read -r -d '' tsconfig; do
	project_dir="$(dirname "$tsconfig")"
	[ -d "$project_dir/src" ] || continue
	require_tool depcruise "arch checks TypeScript dependency boundaries"
	echo "-> Running dependency-cruiser in ${project_dir#"$ROOT_DIR"/}..."
	if ! (cd "$project_dir" && depcruise --config "$STANDARDS_DIR/configs/ts/dependency-cruiser.js" src); then
		echo "TypeScript architecture checks failed in $project_dir"
		exit 1
	fi
done < <(find_project_files "$ROOT_DIR" tsconfig.json)

# Python projects opt in by declaring import-linter configuration in pyproject.toml
# or by providing a root .importlinter file.
while IFS= read -r -d '' pyproject; do
	project_dir="$(dirname "$pyproject")"
	if [ -f "$project_dir/.importlinter" ] || rg -q '^\[tool\.importlinter\]' "$pyproject"; then
		require_tool lint-imports "arch checks configured Python import boundaries"
		echo "-> Running import-linter in ${project_dir#"$ROOT_DIR"/}..."
		if ! (cd "$project_dir" && lint-imports); then
			echo "Python architecture checks failed in $project_dir"
			exit 1
		fi
	fi
done < <(find_project_files "$ROOT_DIR" pyproject.toml)

# Go depguard is executed with the reusable baseline config. Consumers may
# supply a merged golangci-lint config via STANDARDS_GO_LINT_CONFIG.
while IFS= read -r -d '' go_mod; do
	project_dir="$(dirname "$go_mod")"
	require_tool golangci-lint "arch runs the standards Go depguard adapter"
	go_lint_config="${STANDARDS_GO_LINT_CONFIG:-$STANDARDS_DIR/configs/go/depguard.yaml}"
	echo "-> Running Go architecture checks in ${project_dir#"$ROOT_DIR"/}..."
	if ! (cd "$project_dir" && golangci-lint run --config "$go_lint_config" ./...); then
		echo "Go architecture checks failed in $project_dir"
		exit 1
	fi
done < <(find_project_files "$ROOT_DIR" go.mod)

# Rust dependency policy.
while IFS= read -r -d '' cargo_manifest; do
	project_dir="$(dirname "$cargo_manifest")"
	require_tool cargo-deny "arch checks Rust dependency policy"
	echo "-> Running cargo-deny in ${project_dir#"$ROOT_DIR"/}..."
	if ! (cd "$project_dir" && cargo deny check --config "$STANDARDS_DIR/configs/rust/deny.toml"); then
		echo "Rust dependency policy failed in $project_dir"
		exit 1
	fi
done < <(find_project_files "$ROOT_DIR" Cargo.toml)

# Boundary enforces architecture constraints at Elixir compile time.
while IFS= read -r -d '' mix_file; do
	project_dir="$(dirname "$mix_file")"
	if [ -f "$project_dir/config/boundary.exs" ]; then
		require_tool mix "arch executes configured Elixir Boundary checks"
		echo "-> Running Boundary compile checks in ${project_dir#"$ROOT_DIR"/}..."
		if ! (cd "$project_dir" && mix compile --warnings-as-errors); then
			echo "Elixir architecture checks failed in $project_dir"
			exit 1
		fi
	fi
done < <(find_project_files "$ROOT_DIR" mix.exs)

# Konsist runs as a Gradle task when the project declares the plugin and has
# the standard Gradle wrapper.
while IFS= read -r -d '' gradle_file; do
	project_dir="$(dirname "$gradle_file")"
	if [ -f "$project_dir/gradlew" ] && rg -qi 'konsist' "$gradle_file"; then
		require_tool java "arch runs Kotlin Konsist checks"
		echo "-> Running Konsist in ${project_dir#"$ROOT_DIR"/}..."
		if ! (cd "$project_dir" && ./gradlew konsistCheck --no-daemon); then
			echo "Kotlin architecture checks failed in $project_dir"
			exit 1
		fi
	fi
done < <(find_project_files "$ROOT_DIR" build.gradle.kts)

echo "=== arch: all configured architecture checks passed ==="
