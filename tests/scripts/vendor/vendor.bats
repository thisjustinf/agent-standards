#!/usr/bin/env bats
# vendor - Tests for the vendor distribution script
# shellcheck disable=SC2097,SC2098

SCRIPT_DIR="$(cd "$(dirname "${BATS_TEST_FILENAME}")" && pwd)"
STANDARDS_DIR="$(cd "$SCRIPT_DIR/../../../.standards" && pwd)"
PAYLOAD_ROOT="$STANDARDS_DIR"

# Plain assertion helpers (no bats-contrib dependency)
assert_file_exists() {
	[ -f "$1" ] || {
		echo "FAIL: file not found: $1" >&2; return 1
	}
}

assert_contains() {
	echo "$1" | grep -qF -- "$2" || {
		echo "FAIL: '$2' not found in: $1" >&2; return 1
	}
}

setup() {
	CONSUMER_DIR="$(mktemp -d)"
	cd "$CONSUMER_DIR" || exit
	git init -q
	git config user.email "test@test.com"
	git config user.name "Test"
}

teardown() {
	if [ -n "${CONSUMER_DIR:-}" ] && [ -d "$CONSUMER_DIR" ]; then
		rm -rf "$CONSUMER_DIR"
	fi
}

# ─── Language Detection ───────────────────────────────────────────────────────

@test "vendor detects no language indicators" {
	local output
	output=$(PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" 2>&1) || true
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

# ─── TOML [languages] Override ────────────────────────────────────────────────

@test "vendor respects standards.toml [languages] override" {
	cat >"$CONSUMER_DIR/standards.toml" <<'TOML'
[languages]
languages = ["elixir"]
TOML
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/standards.toml"
}

@test "vendor handles empty [languages] section gracefully" {
	cat >"$CONSUMER_DIR/standards.toml" <<'TOML'
[languages]
TOML
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/standards.toml"
}

@test "vendor handles multi-value TOML array correctly" {
	cat >"$CONSUMER_DIR/standards.toml" <<'TOML'
[languages]
languages = ["python", "typescript"]
TOML
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/dependency-cruiser.config.js"
	assert_file_exists "$CONSUMER_DIR/standards.toml"
}

# ─── Mixed Language Detection ─────────────────────────────────────────────────

@test "vendor detects multiple languages from project files" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	echo 'module example.com/test' >"$CONSUMER_DIR/go.mod"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/dependency-cruiser.config.js"
	assert_file_exists "$CONSUMER_DIR/standards.toml"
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

@test "vendor distributes parent-origin files (AGENTS.md, REVIEW.md)" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/AGENTS.md"
	assert_file_exists "$CONSUMER_DIR/REVIEW.md"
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

@test "vendor appends .gitignore entries correctly (no concatenation)" {
	printf '.node_modules/' >"$CONSUMER_DIR/.gitignore"
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	local content
	content=$(cat "$CONSUMER_DIR/.gitignore")
	grep -qxF -- ".standards/" "$CONSUMER_DIR/.gitignore"
	grep -qxF -- ".node_modules/" "$CONSUMER_DIR/.gitignore"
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
	local src_file="$PAYLOAD_ROOT/docs/adr/0009-shell-test-framework.md"
	if [ -f "$src_file" ]; then
		mv "$src_file" "${src_file}.bak"
		PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
		mv "${src_file}.bak" "$src_file"
	fi
}

# ─── Validation ───────────────────────────────────────────────────────────────

@test "vendor fails with non-existent PAYLOAD_ROOT" {
	local output
	output=$(PAYLOAD_ROOT="/nonexistent/path" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" 2>&1) || true
	assert_contains "$output" "FATAL"
}

@test "vendor fails with non-existent ROOT_DIR" {
	local output
	output=$(ROOT_DIR="/nonexistent/root" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" 2>&1) || true
	assert_contains "$output" "FATAL"
}

@test "vendor distributes .github/allowed_signers" {
	echo '{}' >"$CONSUMER_DIR/package.json"
	PAYLOAD_ROOT="$PAYLOAD_ROOT" bash "$PAYLOAD_ROOT/scripts/vendor/vendor.sh" >/dev/null 2>&1
	assert_file_exists "$CONSUMER_DIR/.github/allowed_signers"
}
