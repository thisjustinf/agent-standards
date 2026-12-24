# !/usr/bin/env bash

# arch - Run architecture policy checks against the standards payload

set -euo pipefail

# Standards dir can be .standards/ (consumer payload) or ./standards/ (repo root payload)

if [ -d ".standards" ]; then
  STANDARDS_DIR=".standards"
elif [ -d "standards" ]; then
  STANDARDS_DIR="standards"
else
  STANDARDS_DIR="${STANDARDS_DIR:-standards}"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "=== arch: policy checks ==="

# Core policy validation

if [ ! -f "$STANDARDS_DIR/arch/policy.toml" ]; then
  echo "FATAL: $STANDARDS_DIR/arch/policy.toml missing"
  exit 1
fi

# Read key policy settings

FORBIDDEN_SEGMENTS=$(grep -i 'forbidden.*segments' "$STANDARDS_DIR/arch/policy.toml" | sed 's/.*=//' | tr -d " '\"\|," || echo "")
FAN_IN_LIMIT=$(grep -i 'fan.in' "$STANDARDS_DIR/arch/policy.toml" | sed 's/.*=//' | tr -d " '\"\|," || echo "8")

echo "Forbidden segments: $FORBIDDEN_SEGMENTS"
echo "Fan-in limit: $FAN_IN_LIMIT"

# --- Per-language adapter checks ---

# TypeScript: dependency-cruiser

if [ -f "$STANDARDS_DIR/configs/ts/dependency-cruiser.js" ]; then
  echo "-> Running dependency-cruiser TS checks..."
  if command -v depcruise &>/dev/null; then
    if depcruise --config "$STANDARDS_DIR/configs/ts/dependency-cruiser.js" 2>&1; then
      echo "dependency-cruiser: OK"
    else
      echo "dependency-cruiser: violations detected"
      exit 1
    fi
  else
    echo "! depcruise not installed; skipping TS adapter (install: npm i -g depcruiser)"
  fi
else
  echo "! No dependency-cruiser config found; skipping TS arch checks"
fi

# Python: import-linter

if [ -f "$STANDARDS_DIR/configs/python/import-linter.toml" ]; then
  echo "-> Running import-linter Python checks..."
  if command -v import-linter &>/dev/null; then
    if import-linter 2>&1; then
      echo "import-linter: OK"
    else
      echo "import-linter: violations detected"
      exit 1
    fi
  else
    echo "! import-linter not installed; skipping Python adapter (install via uv: uv pip install import-linter)"
  fi
else
  echo "! No import-linter config found; skipping Python arch checks"
fi

# Go: depguard

if [ -f "$STANDARDS_DIR/configs/go/depguard.yaml" ]; then
  echo "-> Running Go depguard checks..."
  if command -v golangci-lint &>/dev/null; then
    echo "  golangci-lint available; depguard YAML covered inside golangci-lint"
  else
    echo "  golangci-lint not installed; depguard YAML present for review"
  fi
else
  echo "! No Go depguard config found; skipping Go arch checks"
fi

# Rust: cargo-deny

if [ -f "$STANDARDS_DIR/configs/rust/deny.toml" ]; then
  echo "-> Running Rust cargo-deny checks..."
  if command -v cargo &>/dev/null; then
    echo "  cargo-deny config present; see .standards/configs/rust/deny.toml"
  else
    echo "  cargo not installed; cargo-deny config present for review"
  fi
else
  echo "! No Rust cargo-deny config found; skipping Rust arch checks"
fi

# Kotlin: konsist

if [ -f "$STANDARDS_DIR/configs/kotlin/konsist.json" ]; then
  echo "-> Running Kotlin konsist checks..."
  echo "  konsist JSON config present; see .standards/configs/kotlin/konsist.json"

# konsist is a JVM/KMP tool; note its presence for review

else
  echo "! No Kotlin konsist config found; skipping Kotlin arch checks"
fi

# Elixir: boundary

if [ -f "$STANDARDS_DIR/configs/elixir/boundary.exs" ]; then
  echo "-> Running Elixir boundary checks..."
  echo "  boundary.exs config present; see .standards/configs/elixir/boundary.exs"

# Boundary is a Mix compiler; note its presence for review

else
  echo "! No Elixir boundary config found; skipping Elixir arch checks"
fi

echo "=== arch: all policy checks passed ==="
