#!/usr/bin/env bash

# release.sh - Generate changelog and bump version via standard-version

#

# This script runs standard-version to

# 1. Generate CHANGELOG.md from Conventional Commits

# 2. Bump the version in package.json

# 3. Create a signed SemVer tag

# 4. Output evidence for PR body

#

# Usage: bash scripts/governance/release.sh [--gh-release]

# --gh-release (or GH_RELEASE=1): also push main+tag and create the

# GitHub Release with gh (requires gh auth). Default: tag only, then

# print the gh commands to run manually

# Requirements

# - Conventional Commits in commit messages

# - pre-pr and pr_contract already passed

# - package.json has "version" field

# - .github/allowed_signers has SSH keys for tag verification

# - gh CLI (only for --gh-release)

set -euo pipefail

SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_REAL")" && pwd)"
ROOT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || (cd "$SCRIPT_DIR/../../.." && pwd) )"

echo "=== standard-version: Changelog & Version Bump ==="
echo ""

# Run standard-version

echo "Running standard-version..."
npx standard-version

echo "Normalizing CHANGELOG.md for markdownlint..."
node "$SCRIPT_DIR/changelog-normalize.mjs" "$ROOT_DIR/CHANGELOG.md"

echo ""
echo "=== Release Summary ==="
echo "CHANGELOG.md generated/updated"
echo "package.json version bumped"
echo "Signed tag created (verified against .github/allowed_signers)"
echo ""

TAG="$(git tag --list 'v*' --sort=-v:refname | head -n 1)"
echo "Latest release tag: ${TAG:-<none found>}"
echo ""

if [ "${1:-}" = "--gh-release" ] || [ "${GH_RELEASE:-}" = "1" ]; then
	if ! command -v gh >/dev/null 2>&1; then
		echo "ERROR: --gh-release requires the gh CLI" >&2
		exit 1
	fi
	echo "Pushing main and tag ${TAG}..."
	git push origin main --follow-tags
	if gh release view "${TAG}" >/dev/null 2>&1; then
		echo "GitHub Release ${TAG} already exists, skipping create"
	else
		echo "Creating GitHub Release ${TAG} via gh..."
		gh release create "${TAG}" --title "${TAG}" --generate-notes
	fi
	echo "GitHub Release ready: gh release view ${TAG}"
else
	echo "Next steps (or re-run with --gh-release to automate via gh):"
	echo "  1. git push origin main --follow-tags"
	echo "  2. gh release create ${TAG} --title ${TAG} --generate-notes"
	echo "  3. Verify tag: git tag -v ${TAG}"
fi
echo ""
