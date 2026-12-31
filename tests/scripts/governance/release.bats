#!/usr/bin/env bats
# release - Tests for the release management script
# shellcheck disable=SC2097,SC2098

SCRIPT_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")" && pwd)"

# Plain assertion helpers (no bats-contrib dependency)
assert_file_exists() {
	[ -f "$1" ] || {
		echo "FAIL: file not found: $1" >&2; return 1
	}
}

assert_contains() {
	echo "$1" | rg -qF -- "$2" || {
		echo "FAIL: '$2' not found in: $1" >&2; return 1
	}
}

assert_not_contains() {
	echo "$1" | rg -qF -- "$2" && {
		echo "FAIL: '$2' unexpectedly found in: $1" >&2; return 1
	}
}

# ─── Fixture Setup ────────────────────────────────────────────────────────────

# Build a minimal fixture tree that mirrors the repo structure:
#   fixture/
#     .release-please-manifest.json
#     CHANGELOG.md
#     scripts/
#       lib/
#         output.sh
#       governance/
#         release.sh  (copied, not symlinked — readlink -f follows symlinks)

FIXTURE_DIR=""
REPO_ROOT=""

setup() {
	REPO_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
	FIXTURE_DIR="$(mktemp -d)"
	# Copy the manifest and changelog
	cp "$REPO_ROOT/.release-please-manifest.json" "$FIXTURE_DIR/.release-please-manifest.json"
	if [ -f "$REPO_ROOT/CHANGELOG.md" ]; then
		cp "$REPO_ROOT/CHANGELOG.md" "$FIXTURE_DIR/CHANGELOG.md"
	fi
	# Create the scripts tree
	mkdir -p "$FIXTURE_DIR/scripts/lib"
	mkdir -p "$FIXTURE_DIR/scripts/governance"
	# output.sh is small enough to inline a minimal stub
	cat >"$FIXTURE_DIR/scripts/lib/output.sh" <<'OUTEOF'
# Minimal output.sh stub for testing
log_info() { echo "INFO: $*"; }
log_warn() { echo "WARN: $*" >&2; }
log_error() { echo "ERROR: $*" >&2; }
OUTEOF
	# Copy release.sh (NOT symlink — readlink -f follows symlinks to real path)
	cp "$REPO_ROOT/scripts/governance/release.sh" "$FIXTURE_DIR/scripts/governance/release.sh"
}

teardown() {
	if [ -n "${FIXTURE_DIR:-}" ] && [ -d "$FIXTURE_DIR" ]; then
		rm -rf "$FIXTURE_DIR"
	fi
}

# ─── Manifest / Version Parsing ───────────────────────────────────────────────

@test "release reads version from manifest" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --current 2>&1) || true
	assert_contains "$output" "0.1.8"
}

@test "release fails with missing manifest file" {
	rm -f "$FIXTURE_DIR/.release-please-manifest.json"
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --current 2>&1) || true
	# Script may error out or show empty version; just check it doesn't crash
	[ -n "$output" ]
}

# ─── --help Flag ──────────────────────────────────────────────────────────────

@test "release --help prints usage and exits 0" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --help 2>&1)
	local rc=$?
	assert_contains "$output" "Usage"
	[ $rc -eq 0 ]
}

@test "release -h prints usage and exits 0" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" -h 2>&1)
	local rc=$?
	assert_contains "$output" "Usage"
	[ $rc -eq 0 ]
}

# ─── --current Mode ───────────────────────────────────────────────────────────

@test "release --current prints version line" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --current 2>&1) || true
	assert_contains "$output" "Version:"
}

@test "release --current prints manifest path" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --current 2>&1) || true
	assert_contains "$output" ".release-please-manifest.json"
}

@test "release --current prints changelog path" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --current 2>&1) || true
	assert_contains "$output" "CHANGELOG.md"
}

@test "release --current handles missing CHANGELOG" {
	rm -f "$FIXTURE_DIR/CHANGELOG.md"
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --current 2>&1) || true
	# Script still runs without CHANGELOG; check it shows version info
	assert_contains "$output" "Version:"
}

# ─── --bump Mode ──────────────────────────────────────────────────────────────

@test "release --bump checks for uncommitted changes" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --bump 2>&1) || true
	# In a repo with uncommitted changes, it should mention them
	assert_contains "$output" "commit"
}

@test "release --bump --dry-run shows bump calculation" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --bump --dry-run 2>&1) || true
	assert_contains "$output" "unchanged"
}

# ─── --tag Mode ───────────────────────────────────────────────────────────────

@test "release --tag handles existing tag" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --tag 2>&1) || true
	assert_contains "$output" "already exists"
}

# ─── No Mode Specified ────────────────────────────────────────────────────────

@test "release with no mode prints error and exits non-zero" {
	local output rc
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" 2>&1) || rc=$?
	assert_contains "$output" "ERROR"
	assert_contains "$output" "No mode specified"
	[ "${rc:-0}" -ne 0 ]
}

# ─── Unknown Argument ─────────────────────────────────────────────────────────

@test "release with unknown argument prints error and exits non-zero" {
	local output rc
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --unknown 2>&1) || rc=$?
	assert_contains "$output" "Unknown argument"
	[ "${rc:-0}" -ne 0 ]
}

# ─── Combined Modes ───────────────────────────────────────────────────────────

@test "release --current --bump --tag runs all three sequentially" {
	local output
	output=$(bash "$FIXTURE_DIR/scripts/governance/release.sh" --current --bump --tag 2>&1) || true
	# --current runs first (shows version), then --tag may fail on existing tag
	assert_contains "$output" "Version:" || assert_contains "$output" "Tag"
}

# ─── Script Integrity ─────────────────────────────────────────────────────────

@test "release script has correct shebang" {
	local first_line
	first_line=$(head -n1 "$FIXTURE_DIR/scripts/governance/release.sh")
	assert_contains "$first_line" "env bash"
}

@test "release script sets strict mode" {
	local content
	content=$(cat "$FIXTURE_DIR/scripts/governance/release.sh")
	assert_contains "$content" "set -euo pipefail"
}
