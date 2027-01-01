# 0001-trunk-based-delivery

## Status: Accepted

## Scope

Repository workflow and pull-request delivery.

## Context

This repository uses trunk-based development with a single long-lived `main`
branch. Releases are via immutable SemVer tags. Short-lived branches follow the
pattern `<type>/<slice-or-adr>-<short-slug>`.

## Decision

- Single `main` branch, always releasable
- Revert-first recovery strategy
- Feature flags over long-lived feature branches
- Short-lived worktrees for slices/ADRs
- Branch type enforcement: `<type>/<slice-or-adr>-<short-slug>`

## Consequences

- **Good**: Fast feedback, small PRs, easy revert, no merge chaos
- **Bad**: Requires discipline on branch naming; stale branches need rebase

**Related**: `AGENTS.md` section on workflow, `REVIEW.md` merge lifecycle

## Supersedes

none

## Superseded by

none
