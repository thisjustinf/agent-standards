#!/usr/bin/env bash

# test - Shuffled unit/property tests, prints seed, no retries

set -euo pipefail

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) )"

echo "=== test: shuffled unit/property tests ==="

if [ -f "$ROOT_DIR/tests/consumer-smoke.sh" ]; then
	echo "-> Running consumer smoke test (tests/consumer-smoke.sh)..."
	if ! bash "$ROOT_DIR/tests/consumer-smoke.sh"; then
		echo "consumer-smoke failed"
		exit 1
	fi
	echo "consumer-smoke: PASSED"
fi

if [ -f "$ROOT_DIR/pyproject.toml" ] && command -v python &>/dev/null; then
	echo "-> Running Python tests with pytest (shuffled, seed printed, no retries)..."
	SEED=$(python -c "import random, sys; random.seed(); print(random.getrandbits(64))" 2>/dev/null)
	TEST_SEED="$SEED"
	PYTHONHASHSEED="$SEED" \
		python -m pytest --shuffle=random --random-seed="$SEED" -x --tb=short 2>&1 || test_exit=$? || true
	echo "TEST_SEED=$SEED"
	if [ "${test_exit:-0}" -ne 0 ]; then
		echo "Tests failed"
		exit 1
	fi

elif [ -f "$ROOT_DIR/package.json" ] && grep -q '"jest"' "$ROOT_DIR/package.json" 2>/dev/null; then
	echo "-> Running Node.js tests with Jest (shuffled, no retries)..."
	SEED=$(python -c "import random, sys; random.seed(); print(random.getrandbits(64))" 2>/dev/null)
	TEST_SEED="$SEED" npx jest --shuffle=random --random-seed="$SEED" -x --tb=short 2>&1 || test_exit=$? || true
	echo "TEST_SEED=$SEED"
	if [ "${test_exit:-0}" -ne 0 ]; then
		echo "Tests failed"
		exit 1
	fi

elif [ -f "$ROOT_DIR/Cargo.toml" ] && command -v cargo &>/dev/null; then
	echo "-> Running Rust tests with cargo test..."
	PROJECT_HASH=$(git -C "$ROOT_DIR" rev-parse --short HEAD 2>/dev/null || echo "unknown")
	TEST_SEED="${PROJECT_HASH}"
	if cargo test --test '*' -- --test-threads=1 2>&1; then
		echo "Tests passed (seed: $TEST_SEED)"
	else
		echo "Tests failed"
		exit 1
	fi

else
	echo "! No recognized test runner (pytest/jest/cargo) found; test task is a no-op in v1"
	echo "TEST_SEED=no-runner"
fi

echo "=== test: complete ==="
