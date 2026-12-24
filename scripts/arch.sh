#!/usr/bin/env bash
# arch - Run architecture policy checks against the standards payload.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== arch: policy checks ==="

if [ ! -f "$STANDARDS_DIR/arch/policy.toml" ]; then
  echo "FATAL: $STANDARDS_DIR/arch/policy.toml missing"
  exit 1
fi

FORBIDDEN_SEGMENTS=$(grep -i 'forbidden.*segments' "$STANDARDS_DIR/arch/policy.toml" | sed 's/.*=//' | tr -d " '\"\|," || echo "")
FAN_IN_LIMIT=$(grep -i 'fan.in' "$STANDARDS_DIR/arch/policy.toml" | sed 's/.*=//' | tr -d " '\"\|," || echo "8")

echo "Forbidden segments: $FORBIDDEN_SEGMENTS"
echo "Fan-in limit: $FAN_IN_LIMIT"

# Per-language adapter checks
if [ -f "$STANDARDS_DIR/configs/ts/archunit-ts.json" ] || [ -f "$STANDARDS_DIR/configs/ts/archunit-ts.config" ]; then
  echo "-> Running TS archunit checks..."
  if [ -f "$SCRIPT_DIR/arch-adapter-ts.sh" ]; then
    if ! bash "$SCRIPT_DIR/arch-adapter-ts.sh"; then
      echo "TS archunit checks failed"
      exit 1
    fi
  else
    echo "! TS arch adapter missing"
    exit 1
  fi
fi

if [ -f "$STANDARDS_DIR/configs/python/archunit-python.json" ] || [ -f "$STANDARDS_DIR/configs/python/archunit-python.config" ]; then
  echo "-> Running Python archunit checks..."
  if [ -f "$SCRIPT_DIR/arch-adapter-py.sh" ]; then
    if ! bash "$SCRIPT_DIR/arch-adapter-py.sh"; then
      echo "Python archunit checks failed"
      exit 1
    fi
  else
    echo "! Python arch adapter missing"
    exit 1
  fi
fi

echo "=== arch: all policy checks passed ==="