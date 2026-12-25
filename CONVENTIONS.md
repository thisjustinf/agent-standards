# CONVENTIONS.md - Directory Naming and Usage Conventions

This file explains the directory naming scheme used in this repository so that
portfolio consumers and contributors understand the difference between the two
related directories: `standards/` and `.standards/`.

## Background

This repository (`agent-standards`) is designed to be consumed by portfolio repos
via a git submodule mounted at `.standards/`. The naming convention, while
visually similar, serves two distinct purposes.

## `standards/` (visible, git-tracked)

- **Purpose**: The source code directory that contains the foundation's source
  files. This is what gets versioned, committed, and pushed to GitHub.
- **What it contains**: `arch/`, `configs/`, `scripts/`, `skills/`, `evals/`,
  `slice-allowlist.toml`, `standards.toml`, `task-pins.toml`, `templates/`,
  `toolchain/`, and `tasks/`.
- **Who edits it**: The foundation maintainer only.
- **How it's updated**: Maintainer commits to `main`, pushes git tags, portfolio
  repos pull via `git submodule update --remote`.
- **Example path**: `standards/arch/policy.toml`, `standards/skills/adr-author/SKILL.md`

## `.standards/` (hidden, submodule directory)

- **Purpose**: The directory that git submodules are mounted into. Portfolio repos
  run `git submodule add git@github.com:thisjustinf/agent-standards.git .standards`
  to create this directory.
- **What it contains**: A copy/snapshot of the `standards/` content at the
  submodule's tagged commit. Identical in structure but at a specific point in
  history.
- **Who edits it**: Portfolio repo developers (via `git submodule update`), not
  the foundation maintainer directly (though the foundation's changes propagate
  through submodule updates).
- **How it's updated**: Portfolio repo runs `git submodule update --remote` (or
  `--init --recursive`) to pull the latest from the foundation.
- **Example path**: `.standards/arch/policy.toml`, `.standards/skills/adr-author/SKILL.md`

## Why the Names Are Similar

The names are intentionally related because they represent the **same logical
repository** at **two different stages of the consumption lifecycle**:

- `standards/` = the **source** (what's tracked in git, what maintainers edit)
- `.standards/` = the **submodule** (what portfolio repos **consume**)

The similarity is deliberate to emphasize that they represent the same repository
at different stages of the workflow. However, the dot prefix on `.standards/`
signals "this is a special git submodule directory" per git conventions.

## How to Remember the Difference

| Remember this... | Means... |
| ----------------- | ---------- |
| `standards/` (no dot) | Source code, maintained by foundation, versioned in GitHub |
| `.standards/` (dot) | Submodule directory, consumed by portfolio repos, updated via submodule update |

A simple mnemonic: **dot = consumed, no dot = source**.

## Typical Workflow

### Foundation Maintainer

```bash
# Edit source files in standards/
git add standards/skills/new-skill/SKILL.md
git commit -m "add new-skill"
git push origin main
git tag -a v1.1.0 -s
git push origin main --follow-tags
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

- `standards/` = Source (maintainer edits, git tracks, pushes tags)
- `.standards/` = Submodule (portfolio repos mount, update via submodule)
- Both serve the same logical repository but at different lifecycle stages
- The dot prefix on `.standards/` is a git convention for submodule directories
- This design allows the foundation to version and push changes, while portfolio
  repos consume them at their own pace via submodule updates
