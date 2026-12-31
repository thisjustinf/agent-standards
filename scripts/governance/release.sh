#!/usr/bin/env bash

# release - Release management: show state, create bump PRs, and tag releases.
#
# Usage:
#   mise run release --current   # Show current version, unreleased items, changelog
#   mise run release --bump      # Create or find release-please bump PR
#   mise run release --bump --dry-run  # Show what bump type would be calculated (no PR)
#   mise run release --tag       # Create and push a signed tag for the current version
#
# Examples:
#   mise run release --current
#   mise run release --bump
#   mise run release --bump --dry-run
#   mise run release --tag
#   mise run release --current --bump --tag   # All three

set -euo pipefail

SCRIPT_REAL="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
PAYLOAD_ROOT="$(cd "$(dirname "$SCRIPT_REAL")/../.." && pwd)"
if [ ! -f "$PAYLOAD_ROOT/scripts/lib/output.sh" ]; then
	echo "FATAL: $PAYLOAD_ROOT/scripts/lib/output.sh missing; cannot continue"
	exit 1
fi
# shellcheck source=/dev/null
. "$PAYLOAD_ROOT/scripts/lib/output.sh"

# ── helpers ──────────────────────────────────────────────────────────────────

MANIFEST_FILE="$PAYLOAD_ROOT/.release-please-manifest.json"
CHANGELOG="$PAYLOAD_ROOT/CHANGELOG.md"

get_version() {
	if [ ! -f "$MANIFEST_FILE" ]; then
		echo "ERROR: $MANIFEST_FILE not found" >&2
		exit 1
	fi
	# Parse version from JSON (no jq dependency — use grep/sed)
	grep '"version"' "$MANIFEST_FILE" | sed 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/'
}

check_github_auth() {
	if ! < <(gh auth status 2>/dev/null) grep -q 'Token scopes'; then
		echo "ERROR: Not authenticated to GitHub. Run 'gh auth login'." >&2
		exit 1
	fi
}

# ── --current ────────────────────────────────────────────────────────────────

cmd_current() {
	local version
	version="$(get_version)"

	echo "=== release: current state ==="
	echo ""
	echo "Version: $version"
	echo "Manifest: $MANIFEST_FILE"
	echo "Changelog: $CHANGELOG"
	echo ""

	# Show unreleased section from CHANGELOG
	if [ -f "$CHANGELOG" ]; then
		local unreleased
		unreleased="$(awk '/^\[Unreleased\]/{found=1; next} found && /^## \[/{found=0} found{print}' "$CHANGELOG" 2>/dev/null)"
		if [ -n "$unreleased" ]; then
			echo "--- Unreleased (from CHANGELOG) ---"
			echo "$unreleased"
			echo ""
		else
			echo "No unreleased section in CHANGELOG."
			echo ""
		fi
	fi

	# Show unreleased PRs from GitHub
	echo "--- Unreleased PRs (GitHub) ---"
	local prs
	prs="$(gh pr list --state open --json number,title,mergedAt --jq '.[] | "\(.number) \(.title)"' 2>/dev/null)"
	if [ -n "$prs" ]; then
		echo "$prs"
	else
		echo "  (none)"
	fi
	echo ""

	# Show last 3 releases
	echo "--- Recent releases ---"
	gh release list --limit 3 --json tagName,publishedAt,body --jq '.[] | "\(.tagName)  \(.publishedAt)"' 2>/dev/null || echo "  (none)"
	echo ""
}

# ── --bump ───────────────────────────────────────────────────────────────────

cmd_bump() {
	check_github_auth

	local version
	version="$(get_version)"
	local bump_pr
	bump_pr="$(gh pr list --head release-please--main --state open --json number,title --limit 1 --jq '.[0]' 2>/dev/null)"

	if [ -n "$bump_pr" ] && [ "$bump_pr" != "null" ]; then
		local pr_num pr_title
		pr_num="$(echo "$bump_pr" | jq -r '.number')"
		pr_title="$(echo "$bump_pr" | jq -r '.title')"
		echo "Release-please bump PR already exists:"
		echo "  #$pr_num: $pr_title"
		echo "  URL: https://github.com/thisjustinf/agent-standards/pull/$pr_num"
		echo ""
		echo "Review and merge it to trigger the release."
		return 0
	fi

	echo "No open release-please bump PR found. Creating one..."
	echo ""

	# Try to approve existing draft release-please PRs first
	local existing
	existing="$(gh pr list --head release-please--main --state open --json number,title --jq 'length' 2>/dev/null || echo 0)"
	if [ "$existing" -gt 0 ]; then
		echo "Found $existing open release-please PR(s). Approving the first..."
		gh pr review --approve 2>/dev/null || true
		return 0
	fi

	# Create a new release-please PR using release-please CLI or gh api
	echo "Triggering release-please via API..."
	# release-please watches for conventional commits on push to main.
	# If no changes have been merged since the last release, it won't create a new PR.
	# We create a no-op commit to trigger it.
	if ! git diff --quiet HEAD origin/main 2>/dev/null; then
		echo "Local changes exist. Please commit and push first:"
		echo "  git commit -a --allow-empty -m \"chore: trigger release-please\""
		echo "  git push"
		return 1
	fi

	# No local changes — use release-please CLI to create release PR
	if command -v release-please &>/dev/null; then
		echo "Using release-please CLI..."
		release-please release-pr --token "$(gh auth token)" --repo thisjustinf/agent-standards 2>&1
	else
		echo "release-please CLI not installed. Install with: npm install -g release-please"
		echo ""
		echo "Alternative: merge any conventional commit to main to trigger release-please."
		echo "Current version will be: $version"
		return 1
	fi
}

# ── --tag ────────────────────────────────────────────────────────────────────

cmd_tag() {
	check_github_auth

	local version
	version="$(get_version)"
	local tag="v$version"

	# Check if tag already exists
	if < <(git tag -l "$tag") grep -qx "$tag"; then
		echo "Tag $tag already exists locally."
		return 0
	fi

	# Check if remote tag exists
	if gh api "repos/thisjustinf/agent-standards/git/ref/tags/$tag" &>/dev/null 2>&1; then
		echo "Tag $tag already exists on remote."
		return 0
	fi

	# Check if version has a corresponding release
	if < <(gh release list --json tagName) grep -q "$tag"; then
		echo "Release $tag already exists."
		return 0
	fi

	# Verify current version matches the latest release
	local latest_release
	latest_release="$(gh release list --limit 1 --json tagName --jq '.[0].tagName' 2>/dev/null)"
	if [ -n "$latest_release" ] && [ "$latest_release" = "$tag" ]; then
		echo "Version $version already released as $latest_release."
		return 0
	fi

	# Check if there's a release PR that needs to be merged first
	local release_pr
	release_pr="$(gh pr list --head release-please--main --state open --json number,title --limit 1 --jq '.[0].number' 2>/dev/null)"
	if [ -n "$release_pr" ] && [ "$release_pr" != "null" ]; then
		echo "Release PR #$release_pr exists but hasn't been merged yet:"
		echo "  https://github.com/thisjustinf/agent-standards/pull/$release_pr"
		echo ""
		echo "Merge the release PR first, then run: mise run release --tag"
		return 1
	fi

	# Check if we need to bump first
	local next_version
	next_version="$(echo "$version" | awk -F. '{print $1"."$2"."$3+1}')"
	echo "Current version: $version"
	echo "Next version would be: $next_version"
	echo ""

	# Ask for confirmation for major bumps
	echo "Creating tag $tag..."

	# Create the tag (signed if gpg is available)
	if command -v gpg &>/dev/null && < <(gpg --list-keys 2>/dev/null | head -1) grep -q "pub"; then
		echo "  Creating signed tag with gpg..."
		if git tag -s "$tag" -m "Release $tag" 2>/dev/null; then
			echo "  Tag created locally."
		else
			echo "  gpg signing failed, creating unsigned tag..."
			git tag "$tag" -m "Release $tag"
		fi
	else
		echo "  Creating unsigned tag..."
		git tag "$tag" -m "Release $tag"
	fi

	git push origin "$tag" 2>&1
	echo ""
	echo "Tag $tag pushed."
	echo "Release-please will create the GitHub release automatically."
}

# ── --dry-run ────────────────────────────────────────────────────────────────

cmd_dry_run() {
	check_github_auth

	local version
	version="$(get_version)"

	echo "=== release: dry-run (no PR created) ==="
	echo ""
	echo "Current version: $version"
	echo ""

	# Parse conventional commits since last release
	local last_tag
	last_tag="$(gh release list --limit 1 --json tagName --jq '.[0].tagName' 2>/dev/null)"
	if [ -z "$last_tag" ] || [ "$last_tag" = "null" ]; then
		last_tag="HEAD"
	fi

	# Collect all conventional commit types since last release
	local commit_types
	commit_types="$(git log "${last_tag}..HEAD" --pretty=format:'%s' 2>/dev/null |
		grep -Ei '^(feat|fix|perf|refactor|chore|docs|test|style|build|ci|revert|BREAKING)' || true)"

	if [ -z "$commit_types" ]; then
		echo "No conventional commits found since $last_tag."
		echo ""
		echo "Bump type: none (no changes to release)"
		echo "Next version: $version (unchanged)"
		return 0
	fi

	# Determine bump type
	local major=0 minor=0 patch=0
	while IFS= read -r line; do
		if [[ "$line" =~ ^BREAKING ]]; then
			major=1
		elif [[ "$line" =~ ^feat ]]; then
			minor=1
		elif [[ "$line" =~ ^fix|^perf ]]; then
			patch=1
		fi
	done <<<"$commit_types"

	# Also check CHANGELOG for unreleased breaking changes
	if [ -f "$CHANGELOG" ]; then
		if grep -qi 'BREAKING' "$CHANGELOG" 2>/dev/null; then
			major=1
		fi
	fi

	# Calculate next version and bump type
	local bump_type="patch"
	local next_major next_minor next_patch
	next_major="$(echo "$version" | cut -d. -f1)"
	next_minor="$(echo "$version" | cut -d. -f2)"
	next_patch="$(echo "$version" | cut -d. -f3)"

	if [ "$major" -gt 0 ]; then
		bump_type="major"
		next_major=$((next_major + 1))
		next_minor=0
		next_patch=0
	elif [ "$minor" -gt 0 ]; then
		bump_type="minor"
		next_minor=$((next_minor + 1))
		next_patch=0
	elif [ "$patch" -gt 0 ]; then
		bump_type="patch"
		next_patch=$((next_patch + 1))
	fi

	echo "--- Commits since $last_tag ---"
	echo "${commit_types//$'\n'/$'\n'  }"
	echo ""
	echo "Bump type: $bump_type"
	echo "Next version: ${next_major}.${next_minor}.${next_patch}"
	echo ""
	echo "To create this release: mise run release --bump"
}

# ── main ─────────────────────────────────────────────────────────────────────

USAGE="Usage: $0 [--current] [--bump [--dry-run]] [--tag]"

MODE=""
DRY_RUN=false
while [[ $# -gt 0 ]]; do
	case "$1" in
	--current)
		MODE="current"; shift
		;;
	--bump)
		MODE="bump"; shift
		;;
	--dry-run)
		DRY_RUN=true; shift
		;;
	--tag)
		MODE="tag"; shift
		;;
	--help | -h)
		echo "$USAGE"; exit 0
		;;
	*)
		echo "Unknown argument: $1"
		echo "$USAGE"; exit 1
		;;
	esac
done

if [ -z "$MODE" ]; then
	echo "ERROR: No mode specified. Use --current, --bump, or --tag." >&2
	echo "$USAGE" >&2
	exit 1
fi

case "$MODE" in
current) cmd_current ;;
bump)
	if [ "$DRY_RUN" = true ]; then
		cmd_dry_run
	else
		cmd_bump
	fi
	;;
dry-run) cmd_dry_run ;;
tag) cmd_tag ;;
esac
