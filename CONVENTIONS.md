# CONVENTIONS.md - Directory Naming and Usage Conventions

This file explains the directory naming scheme used in this repository so that
portfolio consumers and contributors understand the structure.

## Background

This repository (`agent-standards`) is designed to be consumed by portfolio
repos via a git submodule mounted at `.standards/`. The directory structure
serves two purposes: internal development and external consumption.

## `.standards/` (hidden, submodule directory)

- **Purpose**: The consumable payload checked into this repo. This is what
  portfolio repos vendor via git submodule or pinned sync snapshot.
- **What it contains**: `arch/policy.toml`, `configs/` (per-language adapter
  configs), `scripts/` (organized groups: bootstrap, core, docs, governance,
  infra, lib, skills), `standards.toml`, `task-pins.toml`, and
  `skills/` (7 versioned `SKILL.md` contracts).
- **Who edits it**: The foundation maintainer edits files in `.standards/`
  directly in this repo.
- **How it's updated**: Portfolio repos run `git submodule update --remote`
  (or `--init --recursive`) to pull the latest, or sync a pinned snapshot.
- **Example path**: `.standards/arch/policy.toml`,
  `.standards/scripts/core/verify.sh`, `.standards/skills/adr-author/SKILL.md`

## `scripts/` (visible, root-level)

- **Purpose**: Root-level mirror of `.standards/scripts/` groupings via symlinks.
  `mise` tasks invoke these paths. This allows consumers to reference scripts
  without knowing the internal `.standards/` layout.
- **Who edits it**: The foundation maintainer; portfolio consumers should not modify.
- **How it's updated**: Symlinks are maintained by the foundation; no manual
  intervention needed.

## Why the Names Are Similar

The names are intentionally related because `.standards/` is the **canonical
source** and `scripts/` is a **convenience mirror** of the same content.

The dot prefix on `.standards/` signals "this is a special git submodule
directory" per git conventions.

## How to Remember the Difference

| Directory     | Purpose                                     |
| ------------- | ------------------------------------------- |
| `.standards/` | Canonical payload: skills, configs, scripts |
| `scripts/`    | Root-level convenience mirror (symlinks)    |

A simple mnemonic: **dot = canonical, no dot = convenience mirror**.

## Typical Workflow

### Foundation Maintainer

```bash
# Edit source files in .standards/
git add .standards/skills/new-skill/SKILL.md
git commit -m "add new-skill"
git push origin main
# release-please (GitHub Action) watches for conventional commits
# and opens a release PR automatically
```

### Portfolio Repo Consumer

```bash
# After submodule is set up at .standards/
git submodule update --remote   # Gets latest from foundation
# Now .standards/ has the latest changes
mise run pre-pr   # Run local gates
# Or create a PR against their own main
```

## Summary

- `.standards/` = Canonical payload (skills, configs, scripts, descriptors)
- `scripts/` = Root-level convenience mirror (symlinks to `.standards/scripts/`)
- Portfolio repos vendor `.standards/` at a pinned tag
- The dot prefix on `.standards/` is a git convention for submodule directories
