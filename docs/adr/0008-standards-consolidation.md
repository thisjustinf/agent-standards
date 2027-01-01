# 0008-standards-consolidation

## Status: Proposed

## Scope

Standards payload contents, skill metadata, and internal evaluations.

## Context

This repository previously maintained two divergent directories:

- `standards/` (no dot) — original source for SKILL.md files with YAML
  frontmatter, evals, and `standards/slice-allowlist.toml`.
- `.standards/` (with dot) — consumer-facing payload containing skills (without
  frontmatter), CI workflows, configs, scripts, and architecture policy.

SKILL.md frontmatter blocks diverged. Consumers vendor `.standards/` via git
submodule or pinned snapshot, so `standards/` became an internal source-of-truth
that was easy to forget updating.

Additionally:

- `standards/slice-allowlist.toml` is a repo-internal agent-guard policy file
  declares which paths agents may write to. It is fragile to maintain and
  redundant with git submodule tracking.
- Evals lived at `standards/evals/` but belong at `tests/evals/`.
- SKILL.md files in `.standards/skills/` lack YAML frontmatter (id, name,
  description, version, tags) that agent tooling uses for discovery.

## Decision

### 1. Remove `standards/` directory entirely

All content merges into `.standards/`:

- `standards/skills/*/SKILL.md` frontmatter restored to `.standards/skills/`.
- `.standards/` is the single source of truth — no more divergence risk.

### 2. Move evals to `tests/evals/`

- `standards/evals/adr-author.md` → `tests/evals/adr-author.md`
- Future evals follow the same convention.
- Evals remain outside `.standards/` as repo-internal artifacts.

### 3. Remove `standards/slice-allowlist.toml`

- The static allowlist is a maintenance burden with little practical value.
- Per-slice overrides (`.slice-allowlist.toml` at repo root) remain opt-in.
- Update any references in `CONVENTIONS.md` and `README.md`.

### 4. Add YAML frontmatter to all SKILL.md files

Every `.standards/skills/<name>/SKILL.md` gets:

```yaml
---
id: <skill-name>
name: <Display Name>
description: <One-line description>
version: "0.1.0"
tags: [tag1, tag2]
---
```

## Consequences

- **Good**: Single source of truth eliminates divergence; evals at conventional
  location; SKILL.md files have discoverable metadata; reduced
  maintenance burden
  (no slice-allowlist).
- **Bad**: Breaking change — consumers referencing `standards/` paths must
  update; tooling depending on `standards/slice-allowlist.toml` must migrate
  to per-slice overrides.
- **Neutral**: One-time migration cost with no ongoing overhead.

## Migration Checklist

- [x] Create ADR 0008
- [x] Move `standards/evals/adr-author.md` → `tests/evals/adr-author.md`
- [x] Remove `standards/slice-allowlist.toml` and update references
- [x] Merge SKILL.md content into `.standards/skills/*/SKILL.md` with metadata
- [x] Remove `standards/` directory
- [x] Update doc references (AGENTS.md, CONTRIBUTING.md, CONVENTIONS.md,
      README.md, SECURITY.md, docs/adr/0002, docs/CONSUMPTION.md)
- [x] Update `tests/consumer-smoke.sh` if it references `standards/` paths
- [x] Push and merge

## Supersedes

none

## Superseded by

none

**Related**: ADR 0002 (standards payload and pinning), ADR 0005
(language-neutral architecture policy)
