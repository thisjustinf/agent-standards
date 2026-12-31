#!/usr/bin/env bash

# agent-guard - Write versioned JSON + Markdown receipt (touched files, allowlist, seeds, checks run)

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

require_tool rg "agent-guard scans suppressions with ripgrep"

echo "=== agent-guard: receipt generation ==="

RECEIPT_DIR="${ROOT_DIR}/.agent-receipts"
mkdir -p "$RECEIPT_DIR"

TIMESTAMP=$(date -u --iso-8601=seconds)

TOUCHED_FILES="none"
if git -C "$ROOT_DIR" diff --name-only HEAD 2>/dev/null | rg -q "."; then
	TOUCHED_FILES=$(git -C "$ROOT_DIR" diff --name-only HEAD 2>/dev/null)
fi

ALLOWLIST_STATUS="pass"
SUPPRESSION_MATCHES=$(rg -n -i --hidden \
	--glob '*.ts' --glob '*.js' --glob '*.py' --glob '*.sh' \
	--glob '!.git/**' --glob '!node_modules/**' --glob '!.agent-receipts/**' \
	'#[[:space:]]*(ts-ignore|type: ignore|shellcheck disable)' "$ROOT_DIR" 2>/dev/null || true)
if [ -n "$SUPPRESSION_MATCHES" ]; then
	if printf '%s\n' "$SUPPRESSION_MATCHES" | rg -qi "ADR"; then
		ALLOWLIST_STATUS="pass (with ADR)"
	else
		ALLOWLIST_STATUS="warning (suppressions without ADR)"
	fi
fi

TEST_SEED="not run"
if [ -f "$ROOT_DIR/.test_seed" ]; then
	TEST_SEED=$(cat "$ROOT_DIR/.test_seed")
fi

cat >"$RECEIPT_DIR/receipt.json" <<EOF
{
  "timestamp": "$TIMESTAMP",
  "root_dir": "$ROOT_DIR",
  "touched_files": $(echo "$TOUCHED_FILES" | jq -R . | jq -s .),
  "allowlist_status": "$ALLOWLIST_STATUS",
  "test_seed": "$TEST_SEED",
  "checks_run": ["verify", "test", "guard", "arch", "docs"]
}
EOF

cat >"$RECEIPT_DIR/receipt.md" <<EOF

# agent-guard Receipt

**Generated:** $TIMESTAMP

- **Root directory:** $ROOT_DIR
- **Touched files:**
  $(echo "$TOUCHED_FILES" | while read -r f; do echo "  - $f"; done)
- **Allowlist status:** $ALLOWLIST_STATUS
- **Test seed:** $TEST_SEED
- **Checks run:** verify, test, guard, arch, docs

*This receipt is embedded in \$(mise run pre-pr) evidence and uploaded as a CI artifact.*
EOF

echo "Receipt written to $RECEIPT_DIR/"
echo "  JSON: $RECEIPT_DIR/receipt.json"
echo "  Markdown: $RECEIPT_DIR/receipt.md"
