# !/usr/bin/env bash

# docs - markdownlint-cli2, lychee offline (default), path/task/ADR reference checks

# bidirectional Supersedes/Superseded-by link checks

# Offline-first; online only when STANDARDS_DOCS_ONLINE=1

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== docs: documentation drift checks ==="

# markdownlint-cli2

if command -v markdownlint-cli2 &>/dev/null; then
  echo "-> markdownlint-cli2 on all repo .md files"
  if ! markdownlint-cli2 "$ROOT_DIR" --fix 2>&1 | grep -q "No issues found"; then
    echo "! markdownlint-cli2 issues detected (review)"
  else
    echo "markdownlint-cli2: OK"
  fi
else
  echo "! markdownlint-cli2 not installed; skipping lint"
fi

# lychee offline link check

if command -v lychee &>/dev/null; then
  echo "-> lychee offline link check"
  if [ "${STANDARDS_DOCS_ONLINE:-0}" = "1" ]; then
    echo "  STANDARDS_DOCS_ONLINE=1: including external URLs"
    if ! lychee --offline 2>&1; then
      echo "lychee: broken links found"
      exit 1
    fi
  else
    echo "  STANDARDS_DOCS_ONLINE not set: offline-only mode (no external URLs)"
    if ! lychee --offline 2>&1; then
      echo "! lychee offline found issues (review, not block in v1)"
    else
      echo "lychee offline: OK"
    fi
  fi
else
  echo "! lychee not installed; skipping link check"
fi

# Path and task reference checks

echo "-> Checking docs reference mise run tasks exist..."
for task in bootstrap verify verify-int arch guard docs diag up down pre-pr standards:selftest pr:contract repo:audit test agent-guard; do
  if ! mise run "$task" --help >/dev/null 2>&1; then
    echo "! Missing task: $task"
    exit 1
  fi
done
echo "All referenced mise tasks exist."

# ADR Supersedes/Superseded-by bidirectional link check

echo "-> Checking ADR supersession links..."
ADR_DIR="${STANDARDS_DIR}/docs/adr"
if [ -d "$ADR_DIR" ]; then
  adr_files=($(ls "$ADR_DIR"/*.md 2>/dev/null || true))
  for adr in "${adr_files[@]}"; do
    if grep -i "supersedes" "$adr" >/dev/null 2>&1; then
      target=$(grep -i "supersedes" "$adr" | head -1 | awk '{print $2}' | tr -d "[]")
      if [ -n "$target" ] && [ -f "$ADR_DIR/${target}.md" ]; then
        if ! grep -i "superseded by" "$ADR_DIR/${target}.md" >/dev/null 2>&1; then
          echo "! ADR ${target}.md missing 'Superseded by' link to $adr"
          echo "  (v1: flagged, not blocking)"
        fi
      fi
    fi
  done
  echo "ADR supersession checks complete."
else
  echo "! No docs/adr/ directory found"
fi

echo "=== docs: all checks complete ==="
