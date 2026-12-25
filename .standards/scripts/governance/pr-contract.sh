#!/usr/bin/env bash

# pr:contract - Validate PR title (Conventional Commits) and body sections

set -euo pipefail

USAGE="Usage: $0 --title \"<title>\" --body-file <file>"

TITLE=""
BODY_FILE=""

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

echo "=== pr:contract validation ==="

# Conventional Commits title validation

BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "")"

TITLE_TRIMMED=$(echo "$TITLE" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

if ! echo "$TITLE_TRIMMED" | grep -qP '^(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([a-zA-Z0-9_./-]*\))?!?: .+$'; then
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
	if ! echo "$TITLE_TRIMMED" | grep -qP "^${expected_type}"; then
		echo "FAIL: PR title type '$BRANCH_TYPE_PREFIX' does not match branch type."
		exit 1
	fi
fi

if echo "$BRANCH" | grep -q "^adr/"; then
	if ! echo "$TITLE_TRIMMED" | grep -qP '^docs\(adr\): .+$'; then
		echo "FAIL: adr/* branch must use 'docs(adr): <summary>' title format."
		exit 1
	fi
fi

echo "  Title (Conventional Commits): OK"

# Template headings (body must start from .github/pull_request_template.md;
# see the pr-author skill)

for heading in '# Pull Request' '## Summary' '## Scope & links' '## Risk & rollback' '## Verification' '## Review focus'; do
	if ! echo "$BODY" | grep -qxF "$heading"; then
		echo "FAIL: Missing template heading '$heading'."
		echo "Start from .github/pull_request_template.md (see the pr-author skill)."
		exit 1
	fi
done
echo "  Template headings: OK"

# Required body sections

HAS_REF=false
HAS_ADR=false
HAS_NO_ADR=false
HAS_FLAGS=false
HAS_ROLLBACK=false
HAS_MIGRATION=false
HAS_LARGE_PR=false
HAS_REVIEW_FOCUS=false
HAS_PREPR_BLOCK=false
HAS_COND_CHECKS=false

if echo "$BODY" | grep -qP '^Ref:\s*.+$'; then
	HAS_REF=true
else
	echo "FAIL: Missing 'Ref:' section in PR body (required)."
	exit 1
fi

if echo "$BODY" | grep -qP '^ADR:\s*.+$'; then
	HAS_ADR=true
elif echo "$BODY" | grep -qP '^No-ADR:\s+.+$'; then
	HAS_NO_ADR=true
else
	echo "FAIL: Missing 'ADR:' or 'No-ADR:' section in PR body (required)."
	exit 1
fi

if echo "$BODY" | grep -qP '^Flags:\s*.+$'; then
	HAS_FLAGS=true
else
	echo "FAIL: Missing 'Flags:' section in PR body (required)."
	exit 1
fi

if echo "$BODY" | grep -qP '^Rollback:\s*.+$'; then
	HAS_ROLLBACK=true
else
	echo "FAIL: Missing 'Rollback:' section in PR body (required)."
	exit 1
fi

if echo "$BODY" | grep -qP '^Migration/data:\s*.+$'; then
	HAS_MIGRATION=true
else
	echo "FAIL: Missing 'Migration/data:' section in PR body (required)."
	exit 1
fi

if echo "$BODY" | grep -qP '^Large PR:\s*.+$'; then
	HAS_LARGE_PR=true
fi

if echo "$BODY" | grep -qP '^Review focus:.+$'; then
	HAS_REVIEW_FOCUS=true
else
	echo "FAIL: Missing 'Review focus:' section in PR body (required)."
	exit 1
fi

if echo "$BODY" | grep -qP '<!-- pr-contract:evidence:start -->' && echo "$BODY" | grep -qP '<!-- pr-contract:evidence:end -->'; then
	HAS_PREPR_BLOCK=true
else
	echo "FAIL: Missing pre-pr evidence block markers in PR body."
	exit 1
fi

if echo "$BODY" | grep -qP '^Conditional checks:.+$'; then
	HAS_COND_CHECKS=true
else
	echo "FAIL: Missing 'Conditional checks:' section in PR body (required)."
	exit 1
fi

echo "  Body sections: OK"

echo ""
echo "pr:contract: ALL VALIDATIONS PASSED"
echo "Title: $TITLE_TRIMMED"
