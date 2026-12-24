# 0006-antipattern-rules-and-pinning

## Status: Accepted

## Context
Semgrep rules, escape-hatch bans, and exact tool pins make guardrails reviewable and reproducible.

## Decision
- Semgrep rules versioned in `.standards/configs/semgrep/` (or inline in `guard.sh`)
- Exact tool pins in `standards/toolchain/tool-pins.toml` + `mise.lock`
- Banned grab-bag modules: `utils`, `helpers`, `common`, `misc`, `shared` (require ADR exception)
- Escape hatches (`@ts-ignore`, `# type: ignore`, `//nolint`, `#[allow(...)`, `credo:disable`) flagged without ADR exception
- `agent-guard.sh` records suppression status and redaction state

## Consequences
- **Good**: Guardrails are reviewable, reproducible, and fail-closed
- **Bad**: New rule additions require config updates; suppression without ADR breaks `pr:contract`

**Related**: `scripts/guard.sh`, `.standards/arch/policy.toml`, `pr:contract`, `agent-guard.sh`