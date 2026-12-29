#!/usr/bin/env bash

# up - Compose services with healthchecks and profiles; idempotent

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

require_tool rg "up uses ripgrep to parse standards.toml and health output"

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
	PROJECT_NAME=$(rg -m1 '^project_name' "$STANDARDS_DIR/standards.toml" | cut -d'=' -f2 | tr -d " '\"\)" || echo "agent-standards-default")
fi

echo "Starting services: $PROJECT_NAME"
up_out="$(mktemp)"
if ! $COMPOSE_CMD up -d --build >"$up_out" 2>&1; then
	echo "! docker compose up failed"
	show_trimmed_file "$up_out"
	rm -f "$up_out"
	exit 1
fi
rm -f "$up_out"

MAX_WAIT=120
ELAPSED=0
echo "Waiting for healthchecks (max ${MAX_WAIT}s)..."
while [ $ELAPSED -lt $MAX_WAIT ]; do
	HEALTH=$($COMPOSE_CMD ps --filter "status=healthy" 2>/dev/null | rg -c "healthy" 2>/dev/null || true)
	HEALTH="${HEALTH:-0}"
	if [ "$HEALTH" -gt 0 ]; then
		echo "All services healthy."
		break
	fi
	sleep 2
	ELAPSED=$((ELAPSED + 2))
done

if [ $ELAPSED -ge $MAX_WAIT ]; then
	echo "! Healthchecks timed out after ${MAX_WAIT}s"
	ps_out=$($COMPOSE_CMD ps 2>&1 || true)
	trim_text "$ps_out" 10 10
	exit 1
fi

echo "=== up: all services up and healthy ==="
