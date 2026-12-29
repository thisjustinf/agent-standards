#!/usr/bin/env bash

# down - Stop and remove compose services; idempotent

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

echo "=== down: stopping compose services ==="

if ! command -v docker &>/dev/null; then
	echo "INFO: Docker not available; nothing to stop"
	exit 0
fi

COMPOSE_CMD="docker compose"
if ! $COMPOSE_CMD --version >/dev/null 2>&1; then
	echo "INFO: docker compose not available; nothing to stop"
	exit 0
fi

cd "$ROOT_DIR"

echo "Stopping and removing services..."
down_out="$(mktemp)"
if ! $COMPOSE_CMD down --volumes >"$down_out" 2>&1; then
	echo "! docker compose down had issues, but exiting 0 (idempotent)"
	show_trimmed_file "$down_out"
fi
rm -f "$down_out"

echo "=== down: services stopped and removed ==="
