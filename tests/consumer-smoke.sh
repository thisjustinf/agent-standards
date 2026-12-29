#!/usr/bin/env bash

# consumer-smoke - Prove a fresh repo can consume the .standards payload:
# copy the payload into a temp consumer repo, generate its mise.toml from
# the foundation tasks (paths rewritten to .standards/scripts/...), then
# run bootstrap + verify there. Exits non-zero on any failure.

set -euo pipefail

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) )"
PAYLOAD="$ROOT_DIR/.standards"
if [ ! -f "$PAYLOAD/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD/scripts/lib/output.sh"
require_tool rg "consumer-smoke uses ripgrep to generate consumer mise.toml"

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
	sed -n '/^\[tasks\]/,/^\[/p' "$ROOT_DIR/mise.toml" | rg '^[a-z_]' |
		sed 's|bash scripts/|bash .standards/scripts/|'
	echo ""
	sed -n '/^\[tools\]/,$p' "$ROOT_DIR/mise.toml"
} >"$consumer/mise.toml"

echo "-> adding consumer-required AGENTS.md, REVIEW.md, verify.yml"
printf '# Consumer repo\n\nConsumes the agent-standards payload at .standards/.\n' >"$consumer/AGENTS.md"
printf '# Consumer review\n\nRequired checks: verify (see .github/workflows/verify.yml).\n' >"$consumer/REVIEW.md"
mkdir -p "$consumer/.github/workflows"
cat >"$consumer/.github/workflows/verify.yml" <<'YAML'
name: Verify
on:
  push:
    branches: [main]
jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: mise run verify
YAML

git -C "$consumer" init -q
mise trust "$consumer" >/dev/null 2>&1 || true

echo "-> bootstrap in consumer"
(cd "$consumer" && bash .standards/scripts/bootstrap/bootstrap.sh)

echo "-> verify in consumer"
verify_out="$tmpdir/verify.out"
if ! (cd "$consumer" && mise run verify) >"$verify_out" 2>&1; then
	echo "consumer-smoke: FAIL (verify failed in consumer repo)"
	show_trimmed_file "$verify_out"
	exit 1
fi

echo "=== consumer-smoke: PASS ==="
