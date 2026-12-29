#!/usr/bin/env bash

# standards-selftest - Remove each required file/task in a temp copy and assert non-zero exit

set -euo pipefail

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) )"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== standards:selftest ==="

# Test 1: missing mise.toml

echo "Test 1: missing mise.toml..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/mise.toml"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without mise.toml"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without mise.toml"
fi
rm -rf "$tmpdir"

# Test 2: missing scripts/core/verify.sh

echo "Test 2: missing scripts/core/verify.sh..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/scripts/core/verify.sh"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without verify.sh"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without verify.sh"
fi
rm -rf "$tmpdir"

# Test 3: missing scripts/core/arch.sh

echo "Test 3: missing scripts/core/arch.sh..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/scripts/core/arch.sh"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without arch.sh"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without arch.sh"
fi
rm -rf "$tmpdir"

# Test 4: missing scripts/core/guard.sh

echo "Test 4: missing scripts/core/guard.sh..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/scripts/core/guard.sh"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without guard.sh"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without guard.sh"
fi
rm -rf "$tmpdir"

# Test 5: missing scripts/docs/docs.sh

echo "Test 5: missing scripts/docs/docs.sh..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/scripts/docs/docs.sh"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without docs.sh"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without docs.sh"
fi
rm -rf "$tmpdir"

# Test 6: missing AGENTS.md

echo "Test 6: missing AGENTS.md..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/AGENTS.md"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without AGENTS.md"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without AGENTS.md"
fi
rm -rf "$tmpdir"

# Test 7: missing REVIEW.md

echo "Test 7: missing REVIEW.md..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/REVIEW.md"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without REVIEW.md"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without REVIEW.md"
fi
rm -rf "$tmpdir"

# Test 8: missing .standards/arch/policy.toml

echo "Test 8: missing .standards/arch/policy.toml..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/.standards/arch/policy.toml"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without arch/policy.toml"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without arch/policy.toml"
fi
rm -rf "$tmpdir"

# Test 9: missing .github/workflows/verify.yml

echo "Test 9: missing .github/workflows/verify.yml..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm -rf "$tmpdir/agent-standards-test/.github/workflows/verify.yml"
if mise -C "$tmpdir/agent-standards-test" run verify >/dev/null 2>&1; then
	echo "  FAIL: verify should have failed without .github/workflows/verify.yml"
	rm -rf "$tmpdir"
	exit 1
else
	echo "  PASS: verify fails without .github/workflows/verify.yml"
fi
rm -rf "$tmpdir"

echo ""
echo "=== standards:selftest: ALL TESTS PASSED ==="
