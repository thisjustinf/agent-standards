#!/usr/bin/env bash

# bootstrap - Verify/install the .standards payload and pinned tools

set -euo pipefail

SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_REAL")" && pwd)"
# Script lives at <payload>/scripts/bootstrap/bootstrap.sh, so the payload
# root is two directories above this script's directory.
PAYLOAD_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/../../.." && pwd) )"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/.standards}"

echo "Initializing .standards from payload at $PAYLOAD_ROOT..."

if [ "$STANDARDS_DIR" != "$PAYLOAD_ROOT" ] && [ ! -d "$STANDARDS_DIR" ]; then
	if git -C "$ROOT_DIR" submodule status 2>/dev/null | grep -q "^+.*standards"; then
		git -C "$ROOT_DIR" submodule update --init .standards
	else
		mkdir -p "$STANDARDS_DIR"
		cp -a "$PAYLOAD_ROOT"/. "$STANDARDS_DIR"/
	fi
fi

for f in task-pins.toml standards.toml arch/policy.toml; do
	if [ ! -f "$STANDARDS_DIR/$f" ]; then
		echo "FATAL: $STANDARDS_DIR/$f missing — cannot continue"
		exit 1
	fi
done

if command -v mise &>/dev/null && [ -f "$ROOT_DIR/mise.toml" ]; then
	echo "Installing pinned tools (mise install)..."
	(cd "$ROOT_DIR" && mise install)
fi

echo "bootstrap: environment ready."
