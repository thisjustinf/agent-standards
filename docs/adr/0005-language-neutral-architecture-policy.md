# 0005-language-neutral-architecture-policy

## Status: Accepted

## Context

One policy manifest plus native per-language adapters keeps invariants identical
across stacks.

## Decision

- `.standards/arch/policy.toml` defines language-agnostic invariants (forbidden
    segments, fan-in, layer direction)
- Per-language adapters (`archunit-ts`, `ArchUnitGo`, `ArchUnitRust`, `Konsist`,
    `Boundary`) enforce their respective language's architecture
- Shared graph evaluator handles rules native tools can't express (fan-in
    thresholds, baseline-weakening, ADR exceptions)
- Adapters gracefully skip if their tool is not installed; config files present
    for review

## Consequences

- **Good**: One policy manifest, invariants identical across 6 ecosystems;
    adapters fill gaps
- **Bad**: Adapter gaps handled by shared evaluator; not all languages have native
    tool support yet

**Related**: `.standards/arch/policy.toml`, `scripts/core/arch.sh`, per-language
configs in `.standards/configs/`
