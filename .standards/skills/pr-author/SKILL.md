---
id: pr-author
name: PR Author
description: Create a compliant pull request from the repo template
disable_model_invocation: true
version: "0.1.0"
tags: [pull-request, workflow, governance]
---

# pr-author

<!-- markdownlint-disable MD013 -->

Create a compliant pull request from the repo template.

## Purpose

Generate PRs that follow the repository's contribution conventions and include all required sections.

## Workflow

1. Run `pr-author` skill to scaffold the PR
2. Fill in all required sections: summary, scope, risk, verification, review focus
3. Run `mise run pre-pr` locally and paste evidence block into PR body
4. Open PR using `gh pr create --body-file` with the template

## PR Body Requirements

- Summary: one-paragraph description of the change
- Scope & links: related issues, ADRs, milestones
- Risk & rollback: risk assessment and revert plan
- Verification: steps taken to verify correctness
- Review focus: what reviewers should pay special attention to
- Evidence block: output from `mise run pre-pr` between markers

## Conventions

- PR titles follow Conventional Commits: `<type>(<scope>): <summary>`
- One slice or ADR per PR; no mixed feature + refactor
- Short-lived branches only
- Branch naming: `<type>/<slice-or-adr>-<short-slug>`

## Verification

- CI enforces `pr_contract` for title/body validation
- `pre-pr` gate runs verify, test, and agent_guard
