#!/usr/bin/env bash

# down - Stop and remove compose services; idempotent

set -euo pipefail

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
$COMPOSE_CMD down --volumes 2>&1 || {
	echo "! docker compose down had issues, but exiting 0 (idempotent)"
}

echo "=== down: services stopped and removed ==="
