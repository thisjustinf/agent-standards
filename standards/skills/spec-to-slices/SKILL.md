---
id: spec-to-slices
name: Spec to Slices
description: Convert a specification into implementation slices with layer boundaries
disable_model_invocation: true
version: "0.1.0"
tags: [architecture, slicing, specification]
---
# spec-to-slices Skill

## Purpose

Convert a high-level specification or requirements document into a set of
implementation slices (bounded contexts) with clear layer boundaries.

## Prerequisites

- Access to the specification document (Markdown, YAML, or similar)
- Knowledge of the repo's layer architecture (interface -> application -> domain)
- Access to `mise run` for validation

## Commands

- `spec-to-slices` skill - parse a spec document and output a slice manifest with
    recommended module structures
- `diff-audit` skill - validate no unauthorized cross-layer imports exist between
    generated slices
- `mise run standards_selftest` - prove slice policy holds (no grab-bag modules,
    fan-in within limits)

## Output

- Manifest file describing recommended slices, their public APIs, and layer
    boundaries
- Updated `standards.toml` language/layers configuration if needed

## Risks

- Creating slices that overlap or have circular dependencies
- Assigning domain logic to the wrong layer (e.g., putting IO in the domain layer)
- Generating grab-bag modules (`utils`, `helpers`) as slice entrypoints without
    ADR exception

## Notes

- Slices should follow the layer direction: domain has no framework/IO imports;
    application imports domain only; interface imports application only
- Each slice should have a clear public export boundary (no internal-details
    leakage)
- Consuming repos inherit these slice definitions via `.standards/` submodule or
    sync

---
