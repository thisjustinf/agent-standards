#!/usr/bin/env bash

# test - Shuffled unit/property tests, prints seed, no retries

set -euo pipefail

SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
PAYLOAD_ROOT="$(cd "$(dirname "$SCRIPT_REAL")/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) )"

require_tool rg "test detects test runners with ripgrep"

echo "=== test: shuffled unit/property tests ==="

if [ -f "$ROOT_DIR/tests/consumer-smoke.sh" ]; then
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

if [ -f "$ROOT_DIR/pyproject.toml" ] && command -v python &>/dev/null; then
	echo "-> Running Python tests with pytest (shuffled, seed printed, no retries)..."
	SEED=$(python -c "import random, sys; random.seed(); print(random.getrandbits(64))" 2>/dev/null)
	TEST_SEED="$SEED"
	test_out=$(mktemp)
	if PYTHONHASHSEED="$SEED" python -m pytest --shuffle=random --random-seed="$SEED" -x --tb=short >"$test_out" 2>&1; then
		echo "Tests passed"
	else
		echo "Tests failed"
		show_trimmed_file "$test_out"
		rm -f "$test_out"
		echo "TEST_SEED=$SEED"
		exit 1
	fi
	rm -f "$test_out"
	echo "TEST_SEED=$SEED"

elif [ -f "$ROOT_DIR/package.json" ] && rg -q '"jest"' "$ROOT_DIR/package.json" 2>/dev/null; then
	echo "-> Running Node.js tests with Jest (shuffled, no retries)..."
	SEED=$(python -c "import random, sys; random.seed(); print(random.getrandbits(64))" 2>/dev/null)
	test_out=$(mktemp)
	if TEST_SEED="$SEED" npx jest --shuffle=random --random-seed="$SEED" -x --tb=short >"$test_out" 2>&1; then
		echo "Tests passed"
	else
		echo "Tests failed"
		show_trimmed_file "$test_out"
		rm -f "$test_out"
		echo "TEST_SEED=$SEED"
		exit 1
	fi
	rm -f "$test_out"
	echo "TEST_SEED=$SEED"

elif [ -f "$ROOT_DIR/Cargo.toml" ] && command -v cargo &>/dev/null; then
	echo "-> Running Rust tests with cargo test..."
	PROJECT_HASH=$(git -C "$ROOT_DIR" rev-parse --short HEAD 2>/dev/null || echo "unknown")
	TEST_SEED="${PROJECT_HASH}"
	test_out=$(mktemp)
	if cargo test --test '*' -- --test-threads=1 >"$test_out" 2>&1; then
		echo "Tests passed (seed: $TEST_SEED)"
	else
		echo "Tests failed"
		show_trimmed_file "$test_out"
		rm -f "$test_out"
		exit 1
	fi
	rm -f "$test_out"

else
	echo "! No recognized test runner (pytest/jest/cargo) found; test task is a no-op in v1"
	echo "TEST_SEED=no-runner"
fi

echo "=== test: complete ==="
