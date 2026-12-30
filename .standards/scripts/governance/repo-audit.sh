#!/usr/bin/env bash

# repo:audit - Linear main history + signed release tag verification

# CODEOWNERS advisory for /.standards/, /mise.toml/, /docs/adr/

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
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/.standards}"

require_tool rg "repo-audit inspects history and metadata with ripgrep"

echo "=== repo:audit ==="

# Linear main history check

echo "-> Checking linear main history (no merge commits on main)..."
if git -C "$ROOT_DIR" log --oneline --merges origin/main 2>/dev/null | rg -q "."; then
	echo "  FAIL: Merge commits found on origin/main"
	exit 1
else
	echo "  OK: No merge commits on origin/main"
fi

# Signed tag verification

echo "-> Checking signed release tags..."
TAGS=$(git -C "$ROOT_DIR" tag -l --sort=-version:refname 2>/dev/null || true)
if [ -z "$TAGS" ]; then
	echo "  INFO: No tags found"
else
	for tag in $TAGS; do
		if git -C "$ROOT_DIR" tag -v "$tag" >/dev/null 2>&1; then
			echo "  OK: Tag $tag is properly signed"
		else
			echo "  WARN: Tag $tag could not be verified (may be unsigned)"
		fi
	done
fi

# CODEOWNERS advisory check

echo "-> Checking CODEOWNERS ownership routing..."
CODEOWNERS_FILE="$ROOT_DIR/.github/CODEOWNERS"
if [ -f "$CODEOWNERS_FILE" ]; then
	echo "  CODEOWNERS present at .github/CODEOWNERS"
	for path in "/.standards/" "/mise.toml/" "/docs/adr/"; do
		if rg -q --fixed-strings "$path" "$CODEOWNERS_FILE"; then
			echo "  OK: CODEOWNERS covers $path"
		else
			echo "  WARN: CODEOWNERS does not cover $path"
		fi
	done
else
	echo "  INFO: No .github/CODEOWNERS found (advisory only for solo maintainer)"
fi

# Allow signers file check

ALLOWED_SIGNERS="$ROOT_DIR/.github/allowed_signers"
if [ -f "$ALLOWED_SIGNERS" ]; then
	echo "-> Checking .github/allowed_signers..."
	if rg -q "." "$ALLOWED_SIGNERS"; then
		echo "  OK: allowed_signers file present with entries"
	else
		echo "  WARN: allowed_signers file is empty"
	fi
else
	echo "INFO: No .github/allowed_signers (SSH key verification may use global git config)"
fi

echo ""
echo "=== repo:audit: complete ==="
