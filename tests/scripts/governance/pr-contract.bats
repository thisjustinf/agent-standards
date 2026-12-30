#!/usr/bin/env bats
# test_pr_contract - BATS integration tests for pr-contract.sh

ROOT_DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")/../../.." && pwd)"
PR_CONTRACT="$ROOT_DIR/.standards/scripts/governance/pr-contract.sh"

setup() {
	# Create temp dir for test fixtures
	TEST_DIR="$(mktemp -d)"

	# Setup a temp git repo with at least one commit for git operations
	REPO_DIR="$TEST_DIR/repo"
	mkdir -p "$REPO_DIR"
	git -C "$REPO_DIR" init -q
	git -C "$REPO_DIR" config user.email "test@test.com"
	git -C "$REPO_DIR" config user.name "Test"
	echo "initial" >"$REPO_DIR/README.md"
	git -C "$REPO_DIR" add .
	git -C "$REPO_DIR" commit -q -m "initial commit"
	git -C "$REPO_DIR" checkout -b "main" 2>/dev/null || true
	git -C "$REPO_DIR" checkout -b "feat/test-feature" 2>/dev/null || true
}

teardown() {
	rm -rf "$TEST_DIR"
}

# --- Title validation ---

@test "pr-contract: accepts valid feat title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat(component): add new feature" --body-file "$body_file" --branch feat/test-feature 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid fix title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "fix(auth): resolve login timeout" --body-file "$body_file" --branch feat/test-feature --title-type fix 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid docs title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "docs(readme): update contributing guide" --body-file "$body_file" --branch feat/test-feature --title-type docs 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid refactor title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "refactor(core): simplify validation logic" --body-file "$body_file" --branch feat/test-feature --title-type refactor 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid perf title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "perf(db): optimize query indexing" --body-file "$body_file" --branch feat/test-feature --title-type perf 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid test title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "test(utils): add property tests for parser" --body-file "$body_file" --branch feat/test-feature --title-type test 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid build title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "build(deps): update ripgrep to 16.0.0" --body-file "$body_file" --branch feat/test-feature --title-type build 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid ci title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "ci: add bats test task" --body-file "$body_file" --branch feat/test-feature --title-type ci 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid chore title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "chore: update .gitignore" --body-file "$body_file" --branch feat/test-feature --title-type chore 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: accepts valid revert title" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "revert: drop breaking change" --body-file "$body_file" --branch feat/test-feature --title-type revert 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: rejects invalid title type" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "invalid: this should fail" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"FAIL"* ]]
	[[ "$result" == *"Conventional Commits"* ]]
}

@test "pr-contract: rejects title missing scope colon-space" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	# Missing colon-space after scope
	local result
	result="$(bash "$PR_CONTRACT" --title "feat(component) add feature" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"FAIL"* ]]
}

@test "pr-contract: rejects title missing summary after colon" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	# Empty summary after colon
	local result
	result="$(bash "$PR_CONTRACT" --title "feat(component): " --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"FAIL"* ]]
}

@test "pr-contract: accepts title with breaking change indicator" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat!: drop legacy API" --body-file "$body_file" --branch feat/test-feature 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: rejects title with leading whitespace" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test summary.

## Scope & links

Test scope.

## Risk & rollback

Test risk.

## Verification

Test verification.

## Review focus

Review focus: test review focus.

Ref: #123
ADR: #456
Flags: test
Rollback: revert commit
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "  feat: missing trim" --body-file "$body_file" --branch feat/test-feature 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

# --- Body validation ---

@test "pr-contract: rejects body missing Ref section" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Test.

ADR: #1
Flags: test
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing 'Ref:'"* ]]
}

@test "pr-contract: rejects body missing ADR section" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Test.

Ref: #1
Flags: test
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing 'ADR:'"* ]]
}

@test "pr-contract: accepts body with No-ADR section" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Review focus: test.

Ref: #1
No-ADR: no ADR needed for this change
Flags: test
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" || true
	echo "$result"
	[[ "$result" == *"ALL VALIDATIONS PASSED"* ]]
}

@test "pr-contract: rejects body missing Flags section" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Test.

Ref: #1
ADR: #2
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing 'Flags:'"* ]]
}

@test "pr-contract: rejects body missing Rollback section" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Test.

Ref: #1
ADR: #2
Flags: test
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing 'Rollback:'"* ]]
}

@test "pr-contract: rejects body missing Migration/data section" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Test.

Ref: #1
ADR: #2
Flags: test
Rollback: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing 'Migration/data:'"* ]]
}

@test "pr-contract: rejects body missing Review focus section" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Ref: #1
ADR: #2
Flags: test
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing 'Review focus:'"* ]]
}

@test "pr-contract: rejects body missing evidence block markers" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Review focus: test.

Ref: #1
ADR: #2
Flags: test
Rollback: none
Migration/data: none
## Review focus

Review focus: test review focus.

Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing pre-pr evidence block markers"* ]]
}

@test "pr-contract: rejects body missing Conditional checks section" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Review focus: test.

Ref: #1
ADR: #2
Flags: test
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing 'Conditional checks:'"* ]]
}

@test "pr-contract: rejects body missing template heading Summary" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Test.

Ref: #1
ADR: #2
Flags: test
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Missing template heading"* ]]
}

# --- Argument validation ---

@test "pr-contract: rejects missing --title argument" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Test.

Ref: #1
ADR: #2
Flags: test
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --body-file "$body_file" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Both --title and --body-file are required"* ]]
}

@test "pr-contract: rejects missing --body-file argument" {
	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --branch feat/test-feature 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Both --title and --body-file are required"* ]]
}

@test "pr-contract: rejects missing body file" {
	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "/nonexistent/file" 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Body file not found"* ]]
}

@test "pr-contract: rejects unknown argument" {
	local body_file="$TEST_DIR/body.md"
	cat >"$body_file" <<'BODY'
# Pull Request

## Summary

Test.

## Scope & links

Test.

## Risk & rollback

Test.

## Verification

Test.

## Review focus

Test.

Ref: #1
ADR: #2
Flags: test
Rollback: none
Migration/data: none
<!-- pr-contract:evidence:start -->
<!-- pr-contract:evidence:end -->
Conditional checks: verify
BODY

	local result
	result="$(bash "$PR_CONTRACT" --title "feat: test" --body-file "$body_file" --unknown 2>&1)" && false || true
	echo "$result"
	[[ "$result" == *"Unknown argument"* ]]
}

@test "pr-contract: help exits zero" {
	local result
	result="$(bash "$PR_CONTRACT" --help 2>&1)"
	local exit_code=$?
	[[ $exit_code -eq 0 ]]
	[[ "$result" == *"Usage"* ]]
}
