#!/usr/bin/env bash

# pr:contract - Validate PR title (Conventional Commits) and body sections

set -euo pipefail

SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
PAYLOAD_ROOT="$(cd "$(dirname "$SCRIPT_REAL")/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"

USAGE="Usage: $0 --title \"<title>\" --body-file <file>"

TITLE=""
BODY_FILE=""
BRANCH_OVERRIDE=""
TITLE_TYPE_OVERRIDE=""

while [[ $# -gt 0 ]]; do
	case "$1" in
	--title)
		TITLE="$2"
		shift 2
		;;
	--body-file)
		BODY_FILE="$2"
		shift 2
		;;
	--branch)
		BRANCH_OVERRIDE="$2"
		shift 2
		;;
	--title-type)
		TITLE_TYPE_OVERRIDE="$2"
		shift 2
		;;
	--help | -h)
		echo "$USAGE"
		exit 0
		;;
	*)
		echo "Unknown argument: $1" >&2
		echo "$USAGE" >&2
		exit 1
		;;
	esac
done

if [ -z "$TITLE" ] || [ -z "$BODY_FILE" ]; then
	echo "ERROR: Both --title and --body-file are required." >&2
	echo "$USAGE" >&2
	exit 1
fi

if [ ! -f "$BODY_FILE" ]; then
	echo "ERROR: Body file not found: $BODY_FILE" >&2
	exit 1
fi

BODY=$(cat "$BODY_FILE")

require_tool rg "pr-contract validates title and body with ripgrep"

echo "=== pr:contract validation ==="

# Conventional Commits title validation

BRANCH="${BRANCH_OVERRIDE:-$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")}"

TITLE_TRIMMED=$(echo "$TITLE" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

if ! printf '%s\n' "$TITLE_TRIMMED" | rg -q '^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-zA-Z0-9_./-]*\))?!?: .+$'; then
	echo "FAIL: PR title does not match Conventional Commits pattern."
	echo "Expected: <type>(<scope>): <summary>"
	echo "Got:      $TITLE_TRIMMED"
	exit 1
fi

BRANCH_TYPE_PREFIX=$(echo "$BRANCH" | cut -d'/' -f1 2>/dev/null || echo "")
if [ -n "$BRANCH_TYPE_PREFIX" ] && [ "$BRANCH_TYPE_PREFIX" != "adr" ]; then
	case "$BRANCH_TYPE_PREFIX" in
	feat) expected_type="feat" ;;
	fix) expected_type="fix" ;;
	docs) expected_type="docs" ;;
	*) expected_type="$BRANCH_TYPE_PREFIX" ;;
	esac
	[ -n "$TITLE_TYPE_OVERRIDE" ] && expected_type="$TITLE_TYPE_OVERRIDE"
	if ! printf '%s\n' "$TITLE_TRIMMED" | rg -q "^${expected_type}"; then
		echo "FAIL: PR title type '$BRANCH_TYPE_PREFIX' does not match branch type."
		exit 1
	fi
fi

if printf '%s\n' "$BRANCH" | rg -q "^adr/"; then
	if ! printf '%s\n' "$TITLE_TRIMMED" | rg -q '^docs\(adr\): .+$'; then
		echo "FAIL: adr/* branch must use 'docs(adr): <summary>' title format."
		exit 1
	fi
fi

echo "  Title (Conventional Commits): OK"

# Template headings (body must start from .github/pull_request_template.md;
# see the pr-author skill)

for heading in '# Pull Request' '## Summary' '## Scope & links' '## Risk & rollback' '## Verification' '## Review focus'; do
	if ! printf '%s\n' "$BODY" | rg -qxF "$heading"; then
		echo "FAIL: Missing template heading '$heading'."
		echo "Start from .github/pull_request_template.md (see the pr-author skill)."
		exit 1
	fi
done
echo "  Template headings: OK"

# Required body sections

if ! printf '%s\n' "$BODY" | rg -q '^Ref:[[:space:]]*.+$'; then
	echo "FAIL: Missing 'Ref:' section in PR body (required)."
	exit 1
fi

if ! printf '%s\n' "$BODY" | rg -q '^ADR:[[:space:]]*.+$' &&
	! printf '%s\n' "$BODY" | rg -q '^No-ADR:[[:space:]]+.+$'; then
	echo "FAIL: Missing 'ADR:' or 'No-ADR:' section in PR body (required)."
	exit 1
fi

if ! printf '%s\n' "$BODY" | rg -q '^Flags:[[:space:]]*.+$'; then
	echo "FAIL: Missing 'Flags:' section in PR body (required)."
	exit 1
fi

if ! printf '%s\n' "$BODY" | rg -q '^Rollback:[[:space:]]*.+$'; then
	echo "FAIL: Missing 'Rollback:' section in PR body (required)."
	exit 1
fi

if ! printf '%s\n' "$BODY" | rg -q '^Migration/data:[[:space:]]*.+$'; then
	echo "FAIL: Missing 'Migration/data:' section in PR body (required)."
	exit 1
fi

if ! printf '%s\n' "$BODY" | rg -q '^Review focus:.+$'; then
	echo "FAIL: Missing 'Review focus:' section in PR body (required)."
	exit 1
fi

if ! printf '%s\n' "$BODY" | rg -q '<!-- pr-contract:evidence:start -->' ||
	! printf '%s\n' "$BODY" | rg -q '<!-- pr-contract:evidence:end -->'; then
	echo "FAIL: Missing pre-pr evidence block markers in PR body."
	exit 1
fi

if ! printf '%s\n' "$BODY" | rg -q '^Conditional checks:.+$'; then
	echo "FAIL: Missing 'Conditional checks:' section in PR body (required)."
	exit 1
fi

echo "  Body sections: OK"

echo ""
echo "pr:contract: ALL VALIDATIONS PASSED"
echo "Title: $TITLE_TRIMMED"
