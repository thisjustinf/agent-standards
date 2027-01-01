# 0007-release-tooling

## Status: Accepted

## Scope

Release automation, versioning, and generated changelog.

## Context

This project previously used `standard-version` (local Node.js dependency) for
SemVer releases, version bumping, and CHANGELOG generation. The workflow was:
`mise run release` → conventional commits → `standard-version` → manual GitHub
Release creation.

As a solo maintainer, the operational cost of manual release steps grows with
project maturity. We need a release workflow that is:

- **Automated**: conventional commits should drive releases without manual
  intervention
- **Auditable**: every version bump and CHANGELOG entry must be visible in a PR
- **CI-integrated**: release artifacts (tag, GitHub Release) created automatically
- **PII-free**: no credentials or tokens leaked in release artifacts
- **Low-maintenance**: no local tooling dependency to keep updated

## Decision

Replace `standard-version` with [release-please](https://github.com/googleapis/release-please)
driven by the `googleapis/release-please-action` GitHub Action.

### Approach

1. **Configuration**: `release-please-config.json` (release-type: simple, changelog
   path, manifest path) and `.release-please-manifest.json` (version target)
   seed release-please with the current state (v0.1.6 as last released).
2. **Workflow**: `.github/workflows/release-please.yml` runs release-please on
   every push to `main`. It opens a release PR when conventional commits indicate
   a version bump.
3. **Cleanup**: remove `standard-version` from `package.json`, remove
   `scripts/governance/release.sh`, `scripts/governance/changelog-normalize.mjs`,
   and the `release` task from `mise.toml`.
4. **CHANGELOG**: update the header to reference release-please instead of
   standard-version.
5. **First release**: bootstrap with `release-as: 1.0.0` to create the first
   release-please-driven release.

### Release-please vs standard-version

| Aspect           | standard-version (removed)     | release-please (new)                            |
| ---------------- | ------------------------------ | ----------------------------------------------- |
| Trigger          | Manual `mise run release`      | Automatic on every push to `main`               |
| Changelog        | Generated locally, committed   | Release-please opens a PR updating CHANGELOG.md |
| Version bump     | In the release PR              | In the release PR                               |
| GitHub Release   | Manual `gh release create`     | Auto-created when release PR is merged          |
| Tag              | Created by standard-version    | Created by release-please                       |
| CI on release PR | N/A                            | Requires PAT/GitHub App token (see Caveats)     |
| Tool dependency  | `standard-version` npm package | GitHub Action (no local dependency)             |

### Caveats

- **CI on release PRs**: the default `GITHUB_TOKEN` cannot trigger CI on its own
  PRs. The workflow uses `continue-on-error: true` for the `GITHUB_TOKEN` path
  and documents that the maintainer must approve "Allow GitHub Actions to create
  and approve pull requests" in repo settings for full CI coverage on release PRs.
- **First release**: `release-as: 1.0.0` creates an immediate release PR. This
  is intentional — it establishes the release-please baseline and creates the
  first release-please-driven release.
- **Historical CHANGELOG**: v0.1.2–v0.1.4 sections were empty (no notable
  changes). These are preserved for historical accuracy but release-please will
  append new sections below them.

## Consequences

- **Good**: Zero manual release steps for conventional commits; CHANGELOG stays
  in sync with every merged PR; version bumping is transparent and auditable;
  no local `standard-version` dependency to update.
- **Bad**: Release PRs require initial manual approval ("Allow GitHub Actions to
  create and approve pull requests") for CI to run on them; first release PR
  must be manually merged to bootstrap the workflow.
- **Neutral**: The release PR pattern introduces one additional PR per release
  (the release PR itself), but this is the audit trail.

## Migration Checklist

- [x] Create ADR 0007
- [x] Create `release-please-config.json` with `release-as: 1.0.0`
- [x] Create `.release-please-manifest.json` with v1.0.0 target
- [x] Create `.github/workflows/release-please.yml`
- [x] Update `CHANGELOG.md` header
- [x] Remove `scripts/governance/release.sh`
- [x] Remove `scripts/governance/changelog-normalize.mjs`
- [x] Remove `standard-version` from `package.json`
- [x] Remove `release` task from `mise.toml`
- [x] Push and merge release-please PR (bootstrap v1.0.0)

**Related**: ADR 0001 (trunk-based delivery), `AGENTS.md` section on workflow,
`REVIEW.md` merge lifecycle

## Supersedes

none

## Superseded by

none
