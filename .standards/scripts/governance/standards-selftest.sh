# !/usr/bin/env bash

# standards-selftest - Remove each required file/task in a temp copy and assert non-zero exit

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== standards:selftest ==="

# Test 1: missing mise.toml

echo "Test 1: missing mise.toml..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/mise.toml"
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
  echo "  FAIL: verify should have failed without mise.toml"
  rm -rf "$tmpdir"
  exit 1
else
  echo "  PASS: verify fails without mise.toml"
fi
rm -rf "$tmpdir"

# Test 2: missing scripts/verify.sh

echo "Test 2: missing scripts/verify.sh..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/scripts/verify.sh"
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
  echo "  FAIL: verify should have failed without verify.sh"
  rm -rf "$tmpdir"
  exit 1
else
  echo "  PASS: verify fails without verify.sh"
fi
rm -rf "$tmpdir"

# Test 3: missing scripts/arch.sh

echo "Test 3: missing scripts/arch.sh..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/scripts/arch.sh"
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
  echo "  FAIL: verify should have failed without arch.sh"
  rm -rf "$tmpdir"
  exit 1
else
  echo "  PASS: verify fails without arch.sh"
fi
rm -rf "$tmpdir"

# Test 4: missing scripts/guard.sh

echo "Test 4: missing scripts/guard.sh..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/scripts/guard.sh"
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
  echo "  FAIL: verify should have failed without guard.sh"
  rm -rf "$tmpdir"
  exit 1
else
  echo "  PASS: verify fails without guard.sh"
fi
rm -rf "$tmpdir"

# Test 5: missing scripts/docs.sh

echo "Test 5: missing scripts/docs.sh..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/scripts/docs.sh"
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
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
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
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
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
  echo "  FAIL: verify should have failed without REVIEW.md"
  rm -rf "$tmpdir"
  exit 1
else
  echo "  PASS: verify fails without REVIEW.md"
fi
rm -rf "$tmpdir"

# Test 8: missing standards/arch/policy.toml

echo "Test 8: missing standards/arch/policy.toml..."
tmpdir=$(mktemp -d)
cp -a "$ROOT_DIR" "$tmpdir/agent-standards-test"
rm "$tmpdir/agent-standards-test/standards/arch/policy.toml"
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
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
if mise -C "$tmpdir/agent-standards-test" run verify 2>/dev/null; then
  echo "  FAIL: verify should have failed without .github/workflows/verify.yml"
  rm -rf "$tmpdir"
  exit 1
else
  echo "  PASS: verify fails without .github/workflows/verify.yml"
fi
rm -rf "$tmpdir"

echo ""
echo "=== standards:selftest: ALL TESTS PASSED ==="
