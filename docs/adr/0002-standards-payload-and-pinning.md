# 0002-standards-payload-and-pinning

## Status: Accepted

## Scope

Standards payload distribution and consumer repository setup.

## Context

This repository (`agent-standards`) is the versioned, fail-closed baseline that
portfolio repositories consume. It must be versioned with SemVer tags and
inherited via `.standards/` submodule or pinned sync.

## Decision

- `agent-standards` shipped as a versioned repo with `LICENSE`, `mise.toml`,
  `mise.lock`
- Consumers mount `standards/` at `.standards/` via git submodule pinned to a
  SemVer tag, or via pinned sync snapshot
- `standards.toml` describes languages, layers, paths, compose profiles
- `standards.lock` enforces mode, version, tree sha256; verified by `guard`
- `mise.lock` pins runtimes and exposes uniform tasks: `bootstrap`, `verify`,
  `verify-int`, `arch`, `guard`, `docs`, `diag`, `up`, `down`
- Consumers inherit identical local/CI execution via `mise run verify` etc.

## Consequences

- **Good**: Deterministic toolchain, fail-closed check mode, identical local/CI
  execution
- **Bad**: Consumers must mount `.standards/` correctly; lockfile drift fails
  `guard`

**Related**: `mise.toml`, `.standards/`, `scripts/core/verify.sh`,
`scripts/bootstrap/bootstrap.sh`

## Supersedes

none

## Superseded by

none
