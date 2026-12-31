# agent-standards: Agents

This repository is the shared foundation for portfolio repos targeting various
contexts: AI Infrastructure / Agent Platform, Distributed Systems, Backend,
Full-Stack AI.

## Guidelines for Agents

### 1. Workflow

- All work occurs on short-lived branches: `<type>/<slice-or-adr>-<short-slug>`
  (type ∈ {feat, fix, docs, test, refactor, chore, perf, revert, adr}).
- One slice or ADR per PR; no mixed feature + refactor.
- Before opening a PR, run `mise run pre-pr` locally and paste the generated
  evidence block into the PR body.
- PR titles must follow Conventional Commits: `<type>(<scope>): <summary>`.
- Open PRs with the `pr-author` skill: body from
  `.github/pull_request_template.md` via `gh pr create --body-file`
  (never `--fill` alone), every contract field filled,
  `pre-pr` evidence between the evidence markers.
  `pr-contract` enforces this in CI.
- adr/* branches must use `docs(adr): <summary>` title format.
- Do not commit, paste, log, print, or generate PII, credentials, tokens, private
  keys, customer data, or secrets in code, tests, fixtures, docs, commit
  messages, PR titles/bodies, diagnostics, recordings, or agent outputs. Use
  synthetic values and redact before sharing. (See the canonical PII/secrets
  rule in REVIEW.md.)

### 2. Code Quality Gates

- `mise run verify` runs fast static checks only (format/lint/type, arch, guard,
  docs).
- `mise run test` runs shell regression tests (BATS), consumer smoke tests, and
  detected language unit/property tests; it fails if no test suite is found.
- `mise run guard` runs anti-pattern/secret-PII scans; suppression directives
  require ADR exception.
- `mise run arch` runs architecture policy checks.
- `mise run docs` runs oxfmt, markdownlint, lychee offline, path/task/ADR
  reference checks.
- `mise run pre-pr` orchestrates the full gate (git hygiene, pr:policy, verify,
  test, conditional verify-int, agent-guard, evidence block).

### 3. Recovery

- Revert-first: if a PR introduces a regression, `git revert <commit>` and push
  the revert.
- Do not attempt to "fix forward" on the same branch; revert, then create a new
  PR.
- Required status checks mirror `.github/workflows/verify.yml`: `verify` on push
  to `main`; `pre-pr` (includes `test`), `pr-contract`, `repo-audit` on PRs. No
  CODEOWNERS approval requirement (solo maintainer).

### 4. Standards Consumption

- Consuming repos vendor this repo's `.standards/` payload at their own
  `.standards/` via git submodule pinned to a SemVer tag, or via pinned sync
  snapshot of the `.standards/` directory.
- Every consuming repo must have its own `mise.toml`, `AGENTS.md`, `REVIEW.md`,
  `docs/adr/`, and `.github/workflows/verify.yml` that call `mise run verify`
  (identical tasks).
- Dependency cycles, grab-bag modules (`utils`, `helpers`, `common`, `misc`,
  `shared`), and high fan-in hubs (>8 incoming edges) are forbidden without an
  ADR exception.

### 5. Skills

- Core reusable skills live in `.standards/skills/<name>/SKILL.md`: `adr-author`,
  `spec-to-slices`, `diff-audit`, `runtime-triage`, `incident-postmortem`,
  `perf-bisect`, `pr-author`.
- Each skill has a versioned `SKILL.md`; consumers inherit these.
- Before requesting review, run `diff-audit` skill and `mise run agent-guard`.

### 6. Diagnostics

- `mise run diag` produces a redacted bundle with native collectors (no
  `/usr/bin/pstack`).
- OTel correlation included; redaction of credentials/tokens/PII explicit.

### 7. Release & Pinning

- Releases via immutable SemVer tags on `main`; tags SSH-signed.
- Consumers pin to a release tag at `.standards/`; never track `main` directly.
- Digest-pinned base images in all Dockerfiles; `SOURCE_DATE_EPOCH` for
  reproducibility.
