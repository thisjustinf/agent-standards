# 0005-language-neutral-architecture-policy

## Status: Accepted

## Scope

Architecture policy and language-specific adapters.

## Context

One policy manifest plus native per-language adapters keeps invariants identical
across stacks.

## Decision

- `.standards/arch/policy.toml` defines language-agnostic invariants (forbidden
  segments, fan-in, layer direction)
- Per-language adapters (`archunit-ts`, `ArchUnitGo`, `ArchUnitRust`, `Konsist`,
  `Boundary`) enforce their respective language's architecture
- The shared gate enforces forbidden path segments and executes available
  project adapters from detected roots; missing required tools fail closed.
- Fan-in thresholds, baseline weakening, and ADR exception evaluation are not
  implemented by a universal graph evaluator; language adapters and consumer
  configuration remain responsible for those rules.

## Consequences

- **Good**: One policy manifest and root-level task contract across supported
  ecosystems.
- **Bad**: Some cross-language invariants still need native adapter support and
  cannot be claimed as enforced by the shared gate.

**Related**: `.standards/arch/policy.toml`, `scripts/core/arch.sh`, per-language
configs in `.standards/configs/`

## Supersedes

none

## Superseded by

none
