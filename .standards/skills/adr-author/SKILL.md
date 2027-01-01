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
2. Select the next four-digit number after the highest existing ADR
3. Follow the template and fill in scope, context, decision, and consequences
4. Validate the ADR against repository conventions
5. Place in `docs/adr/` directory

## Conventions

- ADR filenames use four-digit monotonic numbering and kebab-case:
  `NNNN-<short-description>.md`
- Each ADR includes status, scope, context, decision, and consequences.
- Supersession references use the full ADR filename stem and must be
  reciprocal in the superseded ADR.
- Architecture exceptions require explicit justification

## Verification

- Run `mise run docs` to validate ADR references and formatting
- Run `mise run guard` to check for policy violations
