#!/usr/bin/env bash

# up - Compose services with healthchecks and profiles; idempotent

set -euo pipefail

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd) )"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/standards}"

echo "=== up: starting compose services ==="

if ! command -v docker &>/dev/null; then
	echo "FATAL: Docker not available"
	exit 1
fi

COMPOSE_CMD="docker compose"
if ! $COMPOSE_CMD --version >/dev/null 2>&1; then
	echo "FATAL: docker compose not available"
	exit 1
fi

cd "$ROOT_DIR"

PROJECT_NAME="agent-standards-default"
if [ -f "$STANDARDS_DIR/standards.toml" ]; then
	PROJECT_NAME=$(grep -m1 '^project_name' "$STANDARDS_DIR/standards.toml" | cut -d'=' -f2 | tr -d " '\"\)" || echo "agent-standards-default")
fi

echo "Starting services: $PROJECT_NAME"
$COMPOSE_CMD up -d --build 2>&1 || {
	echo "! docker compose up failed"
	exit 1
}

MAX_WAIT=120
ELAPSED=0
echo "Waiting for healthchecks (max ${MAX_WAIT}s)..."
while [ $ELAPSED -lt $MAX_WAIT ]; do
	HEALTH=$($COMPOSE_CMD ps --filter "status=healthy" 2>/dev/null | grep -c "healthy" || echo "0")
	if [ "$HEALTH" -gt 0 ]; then
		echo "All services healthy."
		break
	fi
	sleep 2
	ELAPSED=$((ELAPSED + 2))
done

if [ $ELAPSED -ge $MAX_WAIT ]; then
	echo "! Healthchecks timed out after ${MAX_WAIT}s"
	$COMPOSE_CMD ps
	exit 1
fi

echo "=== up: all services up and healthy ==="
