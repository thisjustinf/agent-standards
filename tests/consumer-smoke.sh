#!/usr/bin/env bash

# consumer-smoke - Prove a fresh repo can consume the .standards payload:
# copy the payload into a temp consumer repo, generate its mise.toml from
# the foundation tasks (paths rewritten to .standards/scripts/...), then
# run bootstrap + verify there. Exits non-zero on any failure.

set -euo pipefail

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) )"
PAYLOAD="$ROOT_DIR/.standards"

echo "=== consumer-smoke: fresh-repo consumption ==="

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
consumer="$tmpdir/consumer"
mkdir -p "$consumer"

echo "-> copying payload .standards/ into consumer repo"
cp -a "$PAYLOAD" "$consumer/.standards"

echo "-> generating consumer mise.toml from foundation tasks + tools"
{
	echo "[tasks]"
	# Rewrite foundation task entrypoints: scripts/<group>/<file>.sh ->
	# .standards/scripts/<group>/<file>.sh
	sed -n '/^\[tasks\]/,/^\[/p' "$ROOT_DIR/mise.toml" | grep -E '^[a-z_]' |
		sed 's|bash scripts/|bash .standards/scripts/|'
	echo ""
	sed -n '/^\[tools\]/,$p' "$ROOT_DIR/mise.toml"
} >"$consumer/mise.toml"

git -C "$consumer" init -q
mise trust "$consumer" >/dev/null 2>&1 || true

echo "-> bootstrap in consumer"
(cd "$consumer" && bash .standards/scripts/bootstrap/bootstrap.sh)

echo "-> verify in consumer"
if ! (cd "$consumer" && mise run verify); then
	echo "consumer-smoke: FAIL (verify failed in consumer repo)"
	exit 1
fi

echo "=== consumer-smoke: PASS ==="
