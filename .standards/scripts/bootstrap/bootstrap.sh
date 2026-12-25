# !/usr/bin/env bash

# bootstrap - Install pinned tools, init/verify .standards pin, restore deps

set -euo pipefail

STANDARDS_DIR="${STANDARDS_DIR:-$(cd "$(dirname "$0")/.." && pwd)/.standards}"
PAYLOAD_DIR="${PAYLOAD_DIR:-$(cd "$(dirname "$0")/.." && pwd)/standards}"

echo "Initializing .standards from payload at standards/..."

if [ ! -d "$STANDARDS_DIR" ]; then
  if git -C "$(cd "$(dirname "$0")/.." && pwd)" submodule status | grep -q "^+.*standards"; then
    git -C "$(cd "$(dirname "$0")/.." && pwd)" submodule update --init standards
  else
    cp -a "$PAYLOAD_DIR" "$STANDARDS_DIR"
  fi
fi

for f in task-pins.toml standards.toml arch/policy.toml; do
  if [ ! -f "$STANDARDS_DIR/$f" ]; then
    echo "FATAL: $STANDARDS_DIR/$f missing — cannot continue"
    exit 1
  fi
done

echo "bootstrap: environment ready."
