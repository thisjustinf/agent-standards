# 0006-antipattern-rules-and-pinning

## Status: Accepted

## Scope

Anti-pattern guards, tool pins, and exception policy.

## Context

Semgrep rules, escape-hatch bans, and exact tool pins make guardrails reviewable
and reproducible.

## Decision

- Anti-pattern rules inline in `.standards/scripts/core/guard.sh` (secret scan via
  betterleaks when installed)
- Exact tool pins in `mise.toml` + `pnpm-lock.yaml`, mirrored in
  `.standards/task-pins.toml`
- Banned grab-bag modules: `utils`, `helpers`, `common`, `misc`, `shared` (require
  ADR exception)
- Escape hatches (`@ts-ignore`, `# type: ignore`, `//nolint`, `#[allow(...)`,
  `credo:disable`) flagged without ADR exception
- `agent-guard.sh` records suppression status and redaction state

## Consequences

- **Good**: Guardrails are reviewable, reproducible, and fail-closed
- **Bad**: New rule additions require config updates; suppression without ADR
  breaks `pr:contract`

**Related**: `scripts/core/guard.sh`, `.standards/arch/policy.toml`,
`pr-contract`, `scripts/core/agent-guard.sh`

## Supersedes

none

## Superseded by

none
