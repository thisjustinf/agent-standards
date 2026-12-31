# Contributing to agent-standards

Thank you for your interest in contributing to agent-standards. This document
covers how to consume, contribute to, and release from this repository.

## Consuming the Standards

The recommended consumption pattern is via git submodule:

```bash
git submodule add https://github.com/thisjustinf/agent-standards.git .standards
git submodule update --init --recursive
```

Your repo should then have:

- `.standards/` — vendored payload (synced via `git submodule update --remote`)
- `mise.toml` — tasks delegating to `.standards/scripts/*/`
- `.github/workflows/verify.yml` — CI gate calling `mise run verify`
- `AGENTS.md` — agent workflow conventions
- `REVIEW.md` — review checklist and task matrix
- `docs/adr/` — architecture decision records

See [docs/adr/0002-standards-payload-and-pinning.md](docs/adr/0002-standards-payload-and-pinning.md)
for the full consumption pattern.

## Contributing Changes

### Workflow

1. Create a short-lived branch: `<type>/<slice>-<slug>`
   (type ∈ feat, fix, docs, test, refactor, chore, perf, revert, adr)
2. Make focused changes on the branch.
3. Run `mise run verify` locally before opening a PR.
4. Open a PR targeting `main`. PR title must follow Conventional Commits.
5. All required status checks must pass before merge.

### Code Quality Gates

| Task        | Command                | When                             |
| ----------- | ---------------------- | -------------------------------- |
| verify      | `mise run verify`      | Always (format/lint/type)        |
| test        | `mise run test`        | BATS, smoke, and language suites |
| arch        | `mise run arch`        | Via pre-pr on PRs                |
| guard       | `mise run guard`       | Via pre-pr on PRs                |
| docs        | `mise run docs`        | Via pre-pr on PRs                |
| pre-pr      | `mise run pre-pr`      | Before PR merge                  |
| agent-guard | `mise run agent-guard` | Always                           |

`mise run test` executes `tests/scripts/**/*.bats` when present, as well as
consumer smoke and supported language suites. BATS is pinned in the repository's
`mise.toml`; failures and projects with no discovered test suite fail the task.
Shell checks prefer `rg` and `fd`, and fall back to `grep` and `find` when those
tools are unavailable.

### Commit Convention

All commits follow [Conventional Commits](https://www.conventionalcommits.org/):

```text
type(scope): description

- type: feat, fix, docs, test, refactor, chore, perf, revert, build, ci, style
- scope: optional, indicates the affected module
- description: imperative mood, lowercase, no period
```

Conventional Commits drive the automated release process (see below).

### PR Requirements

- One slice or ADR per PR — no mixed feature + refactor.
- PR title: `type(scope): summary` (Conventional Commits).
- PR body sections: Overview, Changes, Testing, Changelog (auto-generated).
- All status checks must pass.

## Release Process

This project uses [release-please](https://github.com/googleapis/release-please)
for automated releases. There is no manual `mise run release` task.

### How It Works

1. Push conventional commits to `main`.
2. The release-please GitHub Action detects changes and opens a release PR.
3. The PR contains: version bump, CHANGELOG.md updates, new tag.
4. Merge the release PR → release-please creates the tag and GitHub Release.

### Manual Release

If you need to trigger a release immediately:

```bash
# Push conventional commits to main
git push origin main

# The release-please Action will open a release PR automatically.
# If it does not, trigger manually:
gh workflow run release-please.yml
```

### Versioning

- SemVer: MAJOR.MINOR.PATCH
- MAJOR: breaking changes
- MINOR: new features (non-breaking)
- PATCH: bug fixes

### Signed Tags

All release tags are GPG-signed. Ensure your git is configured:

```bash
git config user.signingkey <your-signing-key>
git config commit.gpgsign true
```

## Review

See [REVIEW.md](REVIEW.md) for the full review checklist and task matrix.

## Architecture Decisions

See [docs/adr/](docs/adr/) for architecture decision records. ADRs document
significant design choices and their context.

## Questions?

Open an issue or PR with your question. We prefer small, focused PRs that are
easy to review.
