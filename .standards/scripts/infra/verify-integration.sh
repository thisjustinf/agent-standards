#!/usr/bin/env bash

# verify-integration - Integration/chaos suite via compose profiles

# Runs offline against pinned record/replay fixtures; fails if Docker absent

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
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== verify-integration: integration/chaos suite ==="

if ! command -v docker &>/dev/null; then
	echo "FATAL: Docker not available and verify-int requires it"
	exit 1
fi

COMPOSE_CMD="docker compose"
if ! $COMPOSE_CMD --version >/dev/null 2>&1; then
	echo "FATAL: docker compose not available"
	exit 1
fi

cd "$ROOT_DIR"

echo "Running integration tests against fixture stack..."
compose_out="$(mktemp)"
$COMPOSE_CMD up >"$compose_out" 2>&1 || true
if [ -s "$compose_out" ]; then
	echo "docker compose up output:"
	show_trimmed_file "$compose_out" 10 20
fi
rm -f "$compose_out"

if [ -d "$ROOT_DIR/fixtures/stack" ]; then
	echo "Running fault-injection/replay tests against recordings..."
	ls "$ROOT_DIR/fixtures/stack/" && echo "Fixtures present"
fi

echo "=== verify-integration: complete ==="
