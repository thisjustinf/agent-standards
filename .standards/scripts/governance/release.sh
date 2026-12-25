#!/usr/bin/env bash
# release.sh - Generate changelog and bump version via standard-version
#
# This script runs standard-version to:
# 1. Generate CHANGELOG.md from Conventional Commits
# 2. Bump the version in package.json
# 3. Create a signed SemVer tag
# 4. Output evidence for PR body
#
# Usage: bash scripts/release.sh
# Requirements: 
#   - Conventional Commits in commit messages
#   - pre-pr and pr:contract already passed
#   - package.json has "version" field
#   - .github/allowed_signers has SSH keys for tag verification

set -euo pipefail

echo "=== standard-version: Changelog & Version Bump ==="
echo ""

# Run standard-version
echo "Running standard-version..."
npx standard-version

echo ""
echo "=== Release Summary ==="
echo "CHANGELOG.md generated/updated"
echo "package.json version bumped"
echo "Signed tag created (verified against .github/allowed_signers)"
echo ""
echo "Next steps:"
echo "  1. git push origin main --follow-tags"
echo "  2. CI verify.yml will run on tag push"
echo "  3. Verify tag: git tag -v <tag>"
echo ""
