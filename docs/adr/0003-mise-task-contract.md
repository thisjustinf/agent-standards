# 0003-mise-task-contract

## Status: Accepted

## Scope

Root mise tasks and their script entrypoints.

## Context

`mise` tasks are the public interface between this repository and its consumers.
Local and CI execution must be identical.

## Decision

- `mise` tasks are the public interface; `scripts/` are internals
- `verify` performs no container/network access and must fail if any configured
  tool or rule file is missing
- Every rule must have a positive fixture and a negative mutation proving non-zero
  exit
- `standards:selftest` removes each required file/task in a temp copy and asserts
  non-zero exit
- CI (`verify.yml`) calls the exact same `mise` tasks / `scripts/*.sh` used
  locally

## Consequences

- **Good**: Local/CI parity, no drift, deterministic failures
- **Bad**: New task addition requires updating both `mise.toml` and `scripts/`
  consistently

**Related**: `mise.toml`, `scripts/`, `.github/workflows/verify.yml`

## Supersedes

none

## Superseded by

none
