---
id: adr-author
name: ADR Author
description: Scaffold and validate Architecture Decision Records
disable_model_invocation: true
version: "0.1.0"
tags: [architecture, adr, documentation]
---

# adr-author

<!-- markdownlint-disable MD013 -->

Scaffold and validate Architecture Decision Records following repository conventions.

## Purpose

Create ADRs that follow the project's architecture documentation standards, ensuring consistency across all architectural decisions.

## Workflow

1. Run `adr-author` skill to scaffold a new ADR
2. Follow the template to document the context, decision, and consequences
3. Validate the ADR against repository conventions
4. Place in `docs/adr/` directory

## Conventions

- ADR filenames use kebab-case: `NNN-<short-description>.md`
- Each ADR includes: status, context, decision, consequences
- ADRs must be cross-referenced in the index
- Architecture exceptions require explicit justification

## Verification

- Run `mise run docs` to validate ADR references and formatting
- Run `mise run guard` to check for policy violations
