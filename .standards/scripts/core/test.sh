#!/usr/bin/env bash

# test - Run every detected language test command without automatic retries.

set -euo pipefail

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

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) )"

require_tool rg "test detects test runners with ripgrep"

echo "=== test: detected language test suites ==="
suite_count=0

if [ -d "$ROOT_DIR/tests/scripts" ]; then
	require_tool bats "test runs shell regression tests with BATS"
	suite_count=$((suite_count + 1))
	echo "-> Running shell tests with BATS..."
	test_out=$(mktemp)
	if bats --recursive "$ROOT_DIR/tests/scripts" >"$test_out" 2>&1; then
		cat "$test_out"
		rm -f "$test_out"
		echo "BATS: PASSED"
	else
		echo "BATS tests failed"
		show_trimmed_file "$test_out"
		rm -f "$test_out"
		exit 1
	fi
fi

if [ -f "$ROOT_DIR/tests/consumer-smoke.sh" ]; then
	suite_count=$((suite_count + 1))
	echo "-> Running consumer smoke test (tests/consumer-smoke.sh)..."
	consumer_out=$(mktemp)
	if ! bash "$ROOT_DIR/tests/consumer-smoke.sh" >"$consumer_out" 2>&1; then
		echo "consumer-smoke failed"
		show_trimmed_file "$consumer_out"
		rm -f "$consumer_out"
		exit 1
	fi
	rm -f "$consumer_out"
	echo "consumer-smoke: PASSED"
fi

while IFS= read -r -d '' manifest; do
	project_dir="$(dirname "$manifest")"
	if [ -d "$project_dir/tests" ] || IFS= read -r -d '' _ < <(find "$project_dir" -maxdepth 2 -type f \( -name 'test_*.py' -o -name '*_test.py' \) -print0 -quit); then
		require_tool python "test runs detected Python suites with pytest"
		suite_count=$((suite_count + 1))
		echo "-> Running Python tests in ${project_dir#"$ROOT_DIR"/}..."
		if ! (cd "$project_dir" && python -m pytest -x --tb=short); then
			echo "Python tests failed in $project_dir"
			exit 1
		fi
	fi
done < <(find_project_files "$ROOT_DIR" pyproject.toml)

while IFS= read -r -d '' manifest; do
	project_dir="$(dirname "$manifest")"
	if has_node_test_script "$manifest"; then
		package_manager="$(node_package_manager "$project_dir" "$ROOT_DIR")" || {
			echo "FATAL: $manifest declares a test script but no supported lockfile was found"
			exit 1
		}
		require_tool "$package_manager" "test runs JavaScript/TypeScript tests declared in $manifest"
		suite_count=$((suite_count + 1))
		echo "-> Running $package_manager test in ${project_dir#"$ROOT_DIR"/}..."
		if ! (cd "$project_dir" && "$package_manager" run test); then
			echo "JavaScript/TypeScript tests failed in $project_dir"
			exit 1
		fi
	fi
done < <(find_project_files "$ROOT_DIR" package.json)

while IFS= read -r -d '' manifest; do
	project_dir="$(dirname "$manifest")"
	require_tool go "test runs Go modules"
	suite_count=$((suite_count + 1))
	echo "-> Running Go tests in ${project_dir#"$ROOT_DIR"/}..."
	if ! (cd "$project_dir" && go test ./...); then
		echo "Go tests failed in $project_dir"
		exit 1
	fi
done < <(find_project_files "$ROOT_DIR" go.mod)

while IFS= read -r -d '' manifest; do
	project_dir="$(dirname "$manifest")"
	require_tool cargo "test runs Rust workspaces"
	suite_count=$((suite_count + 1))
	echo "-> Running Rust tests in ${project_dir#"$ROOT_DIR"/}..."
	if ! (cd "$project_dir" && cargo test --locked); then
		echo "Rust tests failed in $project_dir"
		exit 1
	fi
done < <(find_project_files "$ROOT_DIR" Cargo.toml)

while IFS= read -r -d '' manifest; do
	project_dir="$(dirname "$manifest")"
	require_tool mix "test runs Elixir projects"
	suite_count=$((suite_count + 1))
	echo "-> Running Elixir tests in ${project_dir#"$ROOT_DIR"/}..."
	if ! (cd "$project_dir" && mix test); then
		echo "Elixir tests failed in $project_dir"
		exit 1
	fi
done < <(find_project_files "$ROOT_DIR" mix.exs)

while IFS= read -r -d '' wrapper; do
	project_dir="$(dirname "$wrapper")"
	require_tool java "test runs Kotlin/Gradle projects"
	suite_count=$((suite_count + 1))
	echo "-> Running Gradle tests in ${project_dir#"$ROOT_DIR"/}..."
	if ! (cd "$project_dir" && ./gradlew test --no-daemon); then
		echo "Gradle tests failed in $project_dir"
		exit 1
	fi
done < <(find_project_files "$ROOT_DIR" gradlew)

if [ "$suite_count" -eq 0 ]; then
	echo "FATAL: no test suite found (expected tests/scripts, consumer smoke, or a supported language project)"
	exit 1
fi

echo "=== test: complete ==="
