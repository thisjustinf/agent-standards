# agent-standards: Review

This file governs the review process for this repository and all inherited portfolio repos.

## Review Process

### 1. PR Creation

- Open a PR only after `mise run pre-pr` passes locally.
- The PR body must contain the evidence block copied from `pre-pr` output.
- Fill all required sections in the PR template (supplied at `.github/pull_request_template.md`).
- PR title must follow Conventional Commits and match the branch type.

### 2. Required Status Checks (merge gate)

The following checks must pass as required status checks in CI/CD; there is **no**
CODEOWNERS approval count requirement for a solo maintainer. Branch protection
requires these status checks, not an approval quota.

| Check | Task | When Required |
| --- | --- | --- |
| `verify` | `mise run verify` | Always (fast static: format/lint/type, arch, guard, docs) |
| `test` | `mise run test` | Via `pre-pr` on PRs (shuffled unit/property tests, seed printed) |
| `pr_contract` | `mise run pr_contract` | On PRs (Conventional title + body sections) |
| `pr:policy` | automatic (git diff vs merge-base) | Always (size limits, ADR requirements, lockfile checks) |
| `verify-int` | `mise run verify-int` | When changed paths intersect integration/container profiles; Docker required |
| `release` | `mise run release` | On version bump (CHANGELOG + SemVer tag; `--gh-release` for the GitHub Release) |
| `standards_selftest` | `mise run standards_selftest` | When in agent-standards or payload rules/fixtures changed |
| `repo_audit` | `mise run repo_audit` | On release/pin actions |
| `agent_guard` | embedded in `pre-pr` evidence + CI artifact | Always |

### 3. Merge Lifecycle

- Rebase on `origin/main` before marking ready for review.
- Squash merge into `main`; the PR title becomes the commit message.
- Delete the branch after merge.
- Regressions recovered by `git revert` first, then fix forward in a new PR.

### 4. Exception Handling

- Architecture/guard exceptions require an ADR link (no expiry).
- Quarantine entries require an issue link and reason; no automatic expiry.
- Suppression directives (`@ts-ignore`, `# type: ignore`, `//nolint`,
  `#[allow(...)`, `credo:disable`) are flagged unless covered by an ADR exception.

### 5. PII / Secrets

- **Never commit, paste, log, print, or generate PII, credentials, tokens,
  private keys, customer data, or secrets in code, tests, fixtures, docs,
  commit messages, PR titles/bodies, diagnostics, recordings, or agent outputs.**
- Use synthetic values and redact before sharing.
- If a leak is suspected: stop, do not simply delete the line/commit (history retains it),
  rotate/revoke the secret, and follow the incident process.
- This rule is enforced via `guard` scanning (`mise run guard`) and secret scanning.
