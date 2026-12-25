---
id: adr-author
name: ADR Author
description: Scaffold and validate Architecture Decision Records
disable_model_invocation: true
version: "0.1.0"
tags: [architecture, adr, documentation]
---
# adr-author Skill

## Purpose

Produce a new Architecture Decision Record (ADR) following the repo's ADR
convention and ensure bidirectional supersession link integrity.

## Prerequisites

- Access to `docs/adr/` directory (in this repo; consumers use their own
    `docs/adr/`)
- Knowledge of the ADR template format (see `docs/adr/0000-template.md`)
- Access to `mise run` for validation

## Commands

- `adr-author` skill - scaffold a new ADR with frontmatter, status, context,
    decision, consequences, and supersession fields
- `diff-audit` skill - validate ADR supersession links are bidirectional
- `mise run standards_selftest` - prove ADR policy holds (no missing links, no
    expired exceptions)

## Output

- New file: `docs/adr/NNNN-<slug>.md`
- Updated ADR graph with new node and edges

## Risks

- Forgetting to add the reverse `Superseded by` link in the prior ADR
- Using non-standard filenames or missing the `NNNN-` prefix
- Creating ADRs that violate the grab-bag module ban (paths under `utils`,
    `helpers`, etc.) without an ADR exception

## Notes

- ADRs must not reference grab-bag modules (`utils`, `helpers`, `common`, `misc`,
    `shared`) without an explicit ADR exception
- All ADRs are versioned via immutable SemVer tags on `main`

---
