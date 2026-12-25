# agent-standards

Versioned, fail-closed, polyglot foundation repo for portfolio repositories targeting various contexts:
AI Infrastructure / Agent Platform, Distributed Systems, Backend, Full-Stack AI.

## Philosophy

- **Trunk-Based Development**: Single `main` branch, always releasable; releases via immutable SemVer tags.
- **Polyglot Toolchain**: `mise` pins runtimes and exposes uniform tasks (`bootstrap`, `verify`, `verify-int`, `arch`, `guard`, `docs`, `diag`, `up`, `down`).
- **Deterministic & Fail-Closed**: Every check exits non-zero on failure; no silent retries; no weakened rules.
- **Anti-Pattern Enforcement**: Banned grab-bag modules (`utils`, `helpers`, `common`, `misc`, `shared` without ADR exception); dependency cycles; high fan-in hubs (>8 incoming edges).
- **Documentation Drift Offline-First**: `lychee --offline` by default; nightly online links; bidirectional `Supersedes`/`Superseded by` ADR link checks.
- **Agent & Governance**: Six versioned `SKILL.md` contracts (`adr-author`, `spec-to-slices`, `diff-audit`, `runtime-triage`, `incident-postmortem`, `perf-bisect`); `CODEOWNERS` advisory only (solo maintainer); required status checks gate merges, not approval counts.
- **Supply-Chain Determinism**: Ecosystem lockfiles (`mise.lock`, language lockfiles), digest-pinned base images, `SOURCE_DATE_EPOCH` reproducible builds, content-addressed cache keys.
- **Agent & Git Receipts**: `agent-guard.sh` writes versioned JSON+Markdown receipts (touched files, allowlist status, seeds, checks run); linear `main` history; signed release tags.
- **Tooling**: `standard-version` generates CHANGELOG.md and SemVer tags from Conventional Commits; `scripts/skills/skills.sh` provides status/install/verify for foundation + pstack AI agent skills; `mise run release` automates CHANGELOG + version bump + signed tag.

## Quick Start

```bash
# Clone and bootstrap
git clone git@github.com:thisjustinf/agent-standards.git
cd agent-standards
mise bootstrap           # init .standards, verify pinned tools
mise run verify          # fast static checks (no unit tests)
mise run test            # shuffled unit tests with seed print
mise run arch            # architecture policy checks
mise run guard           # anti-pattern + secret/PII scans
mise run docs            # markdownlint, lychee offline, ADR links
mise run pre-pr          # full PR gate (git hygiene + verify + test + guard + evidence)

# Or run individual checks
mise run verify-int      # integration/chaos (requires Docker)
mise run diag            # redacted diagnostics bundle
mise run repo_audit      # linear main + signed tag verification
```

## Repository Structure

```
agent-standards/
├── .standards/           # Consumable payload (architecture policy, configs, task pins)
├── scripts/              # 17 task entrypoints (bootstrap, verify, arch, guard, docs, etc.)
├── AGENTS.md            # Agent guidelines + PII/secrets canonical rule
├── REVIEW.md            # Review process + required status checks
├── mise.toml            # 17 uniform mise tasks
├── standards/
│   ├── arch/            # Architecture policy + per-language adapter configs
│   ├── configs/         # dependency-cruiser (TS), import-linter (Python), depguard (Go),
│   │                   # deny.toml (Rust), konsist (Kotlin), boundary (Elixir)
│   ├── skills/          # 6 SKILL.md files (adr-author, spec-to-slices, diff-audit,
│   │                   #  runtime-triage, incident-postmortem, perf-bisect)
│   ├── evals/           # Deterministic evaluation fixtures (LLM judges non-gating)
│   └── slice-allowlist.toml  # Per-worktree writeable paths + allowed commands
├── .github/             # GitHub Actions + tooling
│   ├── workflows/       # verify.yml calls mise tasks directly
│   ├── allowed_signers  # SSH fingerprints for signed release tags
│   └── CODEOWNERS       # Advisory only (solo maintainer)
├── standards.toml       # Repo-level descriptor (languages, layers, docker config)
├── AGENTS.md            # Canonical PII/secrets rule (checked literally by check-docs.sh)
├── REVIEW.md            # Review process documentation
├── .gitignore
└── README.md            # This file
```

## Consuming This Repo

Consume via git submodule at `.standards/` pinned to a SemVer tag, or via pinned sync snapshot:

```bash
# Add as submodule
git submodule add git@github.com:thisjustinf/agent-standards.git .standards
# Or sync a specific tag
git devcontainer init --pull-context .standards@818707c
```

Every consuming repo should have its own `mise.toml`, `AGENTS.md`, `REVIEW.md`,
`docs/adr/`, and `.github/workflows/verify.yml` that call `mise run verify`
(identical tasks, same as this foundation).

## License

MIT License - Copyright (c) 2026 Justin F.
