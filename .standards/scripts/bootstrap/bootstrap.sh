#!/usr/bin/env bash

# bootstrap - Verify/install the .standards payload and pinned tools

set -euo pipefail

SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_REAL")" && pwd)"
# Script lives at <payload>/scripts/bootstrap/bootstrap.sh, so the payload
# root is two directories above this script's directory.
PAYLOAD_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"

ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/../../.." && pwd) )"
STANDARDS_DIR="${STANDARDS_DIR:-$ROOT_DIR/.standards}"

require_tool rg "bootstrap checks payload status with ripgrep"

echo "Initializing .standards from payload at $PAYLOAD_ROOT..."

if [ "$STANDARDS_DIR" != "$PAYLOAD_ROOT" ] && [ ! -d "$STANDARDS_DIR" ]; then
	if git -C "$ROOT_DIR" submodule status 2>/dev/null | rg -q "^[+].*standards"; then
		git -C "$ROOT_DIR" submodule update --init .standards
	else
		mkdir -p "$STANDARDS_DIR"
		cp -a "$PAYLOAD_ROOT"/. "$STANDARDS_DIR"/
	fi
fi
STANDARDS_DIR="$(cd "$STANDARDS_DIR" && pwd)"

for f in task-pins.toml standards.toml arch/policy.toml; do
	if [ ! -f "$STANDARDS_DIR/$f" ]; then
		echo "FATAL: $STANDARDS_DIR/$f missing — cannot continue"
		exit 1
	fi
done

if [ -d "$STANDARDS_DIR/skills" ]; then
	mkdir -p "$ROOT_DIR/.agents/skills"
	cp -an "$STANDARDS_DIR/skills/." "$ROOT_DIR/.agents/skills/"
	echo "  foundation skills installed without replacing consumer skills"
fi

if command -v mise &>/dev/null && [ -f "$ROOT_DIR/mise.toml" ]; then
	echo "Installing pinned tools (mise install)..."
	install_out=$(mktemp)
	if ! (cd "$ROOT_DIR" && mise install) >"$install_out" 2>&1; then
		echo "FATAL: mise install failed"
		show_trimmed_file "$install_out"
		rm -f "$install_out"
		exit 1
	fi
	rm -f "$install_out"
	echo "  pinned tools installed"
fi

echo "bootstrap: environment ready."
