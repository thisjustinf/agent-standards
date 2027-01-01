# 0009-shell-test-framework

## Status: Accepted

## Scope

Shell regression test framework and CI invocation.

## Context

This repository uses shell scripts extensively for governance, verification, and
tooling (e.g., `pr-contract.sh`, `pr-author.sh`, `diff-audit.sh`). Prior to this
decision, shell scripts had no formal test suite — correctness relied on manual
testing and CI runs on actual PRs.

The `pr-contract.sh` script in particular validates PR titles and bodies against
the PR contract specification. Its behavior is critical to the repository's
governance model, yet it lacked automated tests.

We need a lightweight, dependency-free test framework for shell scripts that:

- Runs locally without Docker or complex tooling
- Produces clear pass/fail output
- Integrates with `mise` for reproducible tooling
- Works with bash (not sh) for modern shell features

## Decision

### 1. Adopt BATS (Bash Automated Testing System)

- Add `bats = "1.14.0"` to `mise.toml` for reproducible installs.
- Place shell test files at `tests/scripts/<category>/<script-name>.bats`.
- Tests use `@test` annotations and run via `bats tests/scripts/`.

### 2. Directory convention

- `tests/scripts/governance/` — tests for governance scripts (e.g., `pr-contract.sh`).
- `tests/scripts/core/` — tests for core utility scripts.
- Future categories follow the same pattern.

### 3. Test strategy

- Each governance script gets a companion `.bats` file with the same base name.
- Tests use temp directories (`mktemp -d`) for fixtures; `teardown()` cleans up.
- Exit codes and stdout/stderr are captured and asserted with
  `[[ "$result" == *"expected"* ]]`.

## Consequences

- **Good**: Governance scripts are now testable; regressions caught before merge;
  reproducible local testing via `mise run`; clear pass/fail output.
- **Bad**: Adds a new dependency (bats) that consumers must install if they run
  tests locally; BATS is less mature than framework alternatives (but those
  require heavier dependencies).
- **Neutral**: One-time setup cost; future shell scripts should include tests
  from the start.

## Migration Checklist

- [x] Add BATS to `mise.toml`
- [x] Create `tests/scripts/governance/pr-contract.bats`
- [x] Document BATS usage in AGENTS.md and CONTRIBUTING.md
- [x] Integrate `tests/scripts/` into `mise run test`

## Supersedes

none

## Superseded by

none

**Related**: ADR 0007 (release tooling), ADR 0004 (fail-closed no weakening)
