---
id: pr-author
name: PR Author
description: Create a compliant pull request from the repo template
disable_model_invocation: true
version: "0.1.0"
tags: [pull-request, workflow, governance]
---

# pr-author Skill

## Purpose

Create one high-quality pull request that satisfies the repo PR
template and the `pr_contract` gate, from branch to merged `main`.
Use for "open a PR", "create a pull request", or shipping any
completed change for review/merge.

## Prerequisites

- Work is committed on a short-lived branch named
  `<type>/<slice-or-adr>-<short-slug>` with type in `feat fix docs
  test refactor chore perf revert adr` (never PR from `main`)
- `mise run pre-pr` passed locally; keep its output for the
  evidence block
- PR template at `.github/pull_request_template.md` and this
  skill's field list below

## Commands

- `pr-author` skill - start the PR body from the template, never
  from scratch: copy `.github/pull_request_template.md` to a body
  file and fill every field. Keep all template headings (`#
  Pull Request`, `## Summary`, `## Scope & links`, `## Risk &
  rollback`, `## Verification`, `## Review focus`)
- Fill contract fields with real values (empty placeholders fail
  `pr_contract`): `Ref:`, `ADR:` or `No-ADR:` with a reason,
  `Flags:`, `Rollback:`, `Migration/data:`, `Review focus:`,
  `Conditional checks:` (or `Not required: <paths untouched>`)
- Paste the `mise run pre-pr` evidence table between the
  `pr-contract:evidence:start` and `pr-contract:evidence:end`
  markers (not inside a code fence, so it renders as a table);
  never edit evidence to look greener than it was
- Title must be Conventional Commits matching the branch type:
  `<type>(<scope>): <summary>`; `adr/*` branches must use
  `docs(adr): <summary>`
- Add a `Large PR:` justification line when the diff exceeds
  ~400 non-generated lines (soft target; required in spirit
  above ~800)
- `mise run pr_contract -- --title "<title>" --body-file <body>`
  - validate title and body locally before creating the PR
- `gh pr create --base main --head <branch> --title "<title>"
  --body-file <body>` - never `--fill` alone: it bypasses the
  template and every contract field
- `gh pr checks <number> --watch` - fix failures with new
  commits on the same branch; never merge red checks
- Merge only when required checks pass (`mise run pre-pr`,
  `mise run pr_contract`, `mise run repo_audit`):
  `gh pr merge <number> --squash --delete-branch`

## Output

- Open PR URL with template-complete body and evidence block
- All required checks green in CI
- Squash-merged commit on `main`; head branch deleted

## Risks

- Using `--fill` or `gh pr create` without `--body-file`
  produces a body that fails `pr_contract` (missing fields)
- Detached-HEAD checkouts lose the branch name; the CI workflow
  recreates the PR branch locally so branch-type validation
  sees the real `<type>/...` name - do not bypass it
- Force-pushing a shared PR branch or merging with pending
  required checks breaks linear-history/trunk rules
- Evidence markers without real `pre-pr` output, or fields
  filled with placeholders, pass eyeball review but fail the
  contract gate

## Notes

- One slice or ADR per PR; no mixed feature + refactor
- The template is auto-applied by GitHub's web UI for humans,
  but agents must apply it explicitly via `--body-file`
- Contract fields are enforced by `pr_contract` in CI even if
  this skill is skipped; headings are enforced too
- Regressions after merge: revert first (`git revert`), then a
  new PR - never fix forward on the merged branch
