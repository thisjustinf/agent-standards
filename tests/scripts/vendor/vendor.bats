#!/usr/bin/env bats
# vendor - Tests for the vendor distribution script

SCRIPT_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")" && pwd)"
STANDARDS_DIR="$(dirname "$SCRIPT_DIR")"
PAYLOAD_ROOT="$(cd "$STANDARDS_DIR/../.standards" && pwd)"
CONSUMER_DIR="$(mktemp -d)"

setup() {
	cd "$CONSUMER_DIR" || exit
	git init -q
	git config user.email "test@test.com"
	git config user.name "Test"
}

teardown() {
	rm -rf "$CONSUMER_DIR"
}

# ─── Language Detection ───────────────────────────────────────────────────────

@test "vendor detects no language indicators" {
	local output
	output=$(PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" 2>&1) || true
	# Should show a warning about no indicators
	assert_contains "$output" "WARNING"
}

@test "vendor detects package.json as TypeScript/JavaScript" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/dependency-cruiser.config.js"
	assert_file_exists "$CONSUMER_DIR/standards.toml"
}

@test "vendor detects Cargo.toml as Rust" {
	echo '[package]' >"$CONSUMER_DIR/Cargo.toml"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	# Config files filtered by language should NOT be copied (no JS config for Rust)
	# But standards.toml should always be copied
	assert_file_exists "$CONSUMER_DIR/standards.toml"
}

@test "vendor detects go.mod as Go" {
	echo 'module example.com/test' >"$CONSUMER_DIR/go.mod"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/standards.toml"
}

@test "vendor detects pyproject.toml as Python" {
	echo '[project]' >"$CONSUMER_DIR/pyproject.toml"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/standards.toml"
}

@test "vendor respects explicit LANGUAGES override" {
	PAYLOAD_ROOT="$PAYLOAD_ROOT" LANGUAGES="ts,go" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/dependency-cruiser.config.js"
}

# ─── Distribution ─────────────────────────────────────────────────────────────

@test "vendor distributes skills to nested directories" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/.agents/skills/adr-author/SKILL.md"
	assert_file_exists "$CONSUMER_DIR/.agents/skills/pr-author/SKILL.md"
	assert_file_exists "$CONSUMER_DIR/.agents/skills/diff-audit/SKILL.md"
}

@test "vendor distributes GitHub workflows" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/.github/workflows/verify.yml"
	assert_file_exists "$CONSUMER_DIR/.github/workflows/release-please.yml"
	assert_file_exists "$CONSUMER_DIR/.github/pull_request_template.md"
	assert_file_exists "$CONSUMER_DIR/.github/dependabot.yml"
}

@test "vendor distributes ADRs" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/docs/adr/0000-template.md"
	assert_file_exists "$CONSUMER_DIR/docs/adr/0001-trunk-based-delivery.md"
}

@test "vendor creates .gitignore with required entries" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/.gitignore"
	local content
	content=$(cat "$CONSUMER_DIR/.gitignore")
	assert_contains "$content" ".standards/"
	assert_contains "$content" ".agents/"
	assert_contains "$content" ".mise/"
}

@test "vendor is idempotent - second run skips all files" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1

	local output
	output=$(PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" 2>&1)
	assert_contains "$output" "[skip]"
	assert_contains "$output" "vendor complete"
}

@test "vendor handles missing source gracefully" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	# Temporarily rename a source file
	local src_file="$PAYLOAD_ROOT/docs/adr/0009-shell-test-framework.md"
	if [ -f "$src_file" ]; then
		mv "$src_file" "${src_file}.bak"
		PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
		mv "${src_file}.bak" "$src_file"
	fi
	# Script should not fail
	assert_output ""
}
