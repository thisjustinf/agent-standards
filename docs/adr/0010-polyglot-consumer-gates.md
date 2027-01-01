# 0010-polyglot-consumer-gates

## Status: Accepted

## Scope

Consumer bootstrap, project discovery, language gates, architecture adapters,
receipts, and ADR validation for repositories using the `.standards/` payload.

## Context

Consumers may contain one or more language projects at different workspace
depths. Root-only discovery and language-specific assumptions caused nested
projects and their tests, lockfiles, and architecture boundaries to go
unchecked. Agent setup and receipts also needed to preserve consumer-owned
files and report only verifiable evidence.

## Decision

- Keep `mise.toml` and `mise.lock` consumer-owned at repository root; the
  payload remains read-only.
- Discover nested language project roots while excluding vendored and build
  output directories. Run each detected test project and fail when its
  required runner is unavailable.
- Execute architecture tools from detected project roots. Keep language
  adapters native and require consumer configuration where package boundaries
  cannot be inferred safely.
- Install inherited skills without overwriting consumer-owned skills.
- Record staged, unstaged, and untracked paths in receipts, and record only
  checks supplied by the orchestration gate.
- Require four-digit contiguous ADR numbering, a Scope section, and reciprocal
  supersession references.

## Consequences

- **Good**: Nested and mixed-language consumers use the same root task contract
  while retaining their own runtimes, lockfiles, and project configuration.
- **Bad**: Consumers still configure native architecture boundaries where
  naming and layering differ; supported project manifests and runners remain
  explicit rather than guessed. Universal fan-in enforcement is still absent.

## Supersedes

none

## Superseded by

none
