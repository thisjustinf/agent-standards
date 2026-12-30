---
id: spec-to-slices
name: Spec to Slices
description: Convert a specification into implementation slices with layer boundaries
disable_model_invocation: true
version: "0.1.0"
tags: [architecture, slicing, specification]
---

# spec-to-slices

<!-- markdownlint-disable MD013 -->

Convert a specification into implementation slices with layer boundaries.

## Purpose

Break down a technical specification into discrete, implementable slices with clear layer boundaries and dependencies.

## Workflow

1. Provide the specification document or description
2. Run `spec-to-slices` to generate slice breakdown
3. Review slice boundaries and dependency graph
4. Validate each slice is independently implementable

## Output

- Ordered list of implementation slices
- Layer boundaries for each slice
- Dependency graph between slices
- Acceptance criteria per slice
- Risk assessment per slice

## Slice Requirements

- Each slice must be independently testable
- Clear input/output boundaries
- Minimal dependencies on other slices
- Defined completion criteria

## Integration

- Slices map to branch naming: `<type>/<slice-id>-<slug>`
- One slice per PR following contribution conventions
- ADR required for cross-layer dependencies

## Verification

- Run `mise run verify` after each slice implementation
- Use `pre-pr` gate before opening PRs
