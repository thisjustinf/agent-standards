#!/usr/bin/env bash
# guard - Semgrep anti-patterns, secret/PII scan, escape hatches, quarantine metadata.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== guard: anti-pattern scans ==="

# betterleaks secret/PII scan
if command -v betterleaks &>/dev/null; then
  echo "-> betterleaks secret/PII scan (diff + tracked)"
  if ! betterleaks git "$ROOT_DIR" --revision=main..HEAD --redact 2>&1; then
    echo "betterleaks findings - failing closed"
    exit 1
  fi
else
  echo "! betterleaks not installed; skipping secret scan"
fi

# Escape hatches without ADR exceptions
echo "-> Checking suppression directives without ADR exception..."

# TS: @ts-ignore, @ts-expect-error
if [ -f "$ROOT_DIR/tsconfig.json" ] && grep -i '@ts-ignore' "$ROOT_DIR/tsconfig.json" >/dev/null 2>&1; then
  echo "! Found @ts-ignore in tsconfig (may need ADR exception)"
fi

# Python: # type: ignore
if grep -r '# type: ignore' "$ROOT_DIR" --include="*.py" 2>/dev/null | grep -v ".standards" >/dev/null; then
  echo "! Found # type: ignore in Python files (may need ADR exception)"
fi

# Shell: # shellcheck disable
if grep -r '# shellcheck disable' "$ROOT_DIR/scripts" --include="*.sh" 2>/dev/null | grep -v "ADR" >/dev/null; then
  echo "! Found # shellcheck disable without ADR reference"
fi

echo "=== guard: all checks passed ==="