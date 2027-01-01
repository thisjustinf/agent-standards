# Consuming agent-standards

Add agent-standards to a new project in three steps: vendor the payload,
configure mise, and wire up CI.

## 1. Vendor the `.standards/` payload

Choose one method. Both pin to a released SemVer tag. Never track `main`
directly.

### Option A: git submodule (recommended)

```bash
git submodule add \
  https://github.com/<owner>/agent-standards.git \
  .standards
git submodule update --init --recursive
```

To upgrade later:

```bash
git submodule update --remote .standards
```

### Option B: Pinned snapshot

```bash
curl -sL \
  "https://github.com/<owner>/agent-standards/archive/refs/tags/v0.1.8.tar.gz" \
  | tar -xz --strip-components=3 -f - \
    "agent-standards-v0.1.8/.standards"
```

## 2. mise.toml

Copy the root `mise.toml` from agent-standards and place it at your project
root. The `[tasks]` section defines all available commands. The `[tools]`
section pins every tool version.

### Minimal example (single language)

```toml
# mise.toml — agent-standards tasks for a Rust project

[tasks]
bootstrap        = "bash .standards/scripts/bootstrap/bootstrap.sh"
install-hooks    = "pre-commit install"
pre-pr           = "bash .standards/scripts/core/pre-pr.sh"
verify           = "bash .standards/scripts/core/verify.sh"
verify-int       = "bash .standards/scripts/infra/verify-integration.sh"
arch             = "bash .standards/scripts/core/arch.sh"
guard            = "bash .standards/scripts/core/guard.sh"
docs             = "bash .standards/scripts/docs/docs.sh"
diag             = "bash .standards/scripts/docs/diag.sh"
up               = "bash .standards/scripts/infra/up.sh"
down             = "bash .standards/scripts/infra/down.sh"
test             = "bash .standards/scripts/core/test.sh"
agent-guard      = "bash .standards/scripts/core/agent-guard.sh"
skills             = "bash .standards/scripts/skills/skills.sh"
pr-contract        = "bash .standards/scripts/governance/pr-contract.sh"
repo-audit         = "bash .standards/scripts/governance/repo-audit.sh"
standards-selftest = "bash .standards/scripts/governance/standards-selftest.sh"

[tools]
ast-grep         = "0.51.4"
betterleaks      = "2.0.3"
fd               = "10.5.2"
cargo-deny       = "0.22.3"
golangci-lint    = "2.16.0"
lychee           = "0.24.2"
npm:dependency-cruiser = "18.9.1"
npm:markdownlint-cli2  = "0.25.0"
npm:oxfmt                = "0.85.0"
pipx             = "latest"
uv               = "0.14.0"
pipx:import-linter   = "2.18"
pre-commit       = "latest"
ripgrep          = "16.0.0"
shellcheck       = "0.12.0"
shfmt            = "3.15.0"
```

### Mixed-language example

For projects with multiple languages, keep the same `mise.toml` but adjust
the `[tools]` section to include only the tools your project actually needs.
The `pre-pr` task will auto-detect available tools and skip missing ones at
runtime.

```toml
# mise.toml — agent-standards tasks for a mixed Rust + Python project

[tasks]
# Same task definitions as above …

[tools]
ast-grep         = "0.51.4"
betterleaks      = "2.0.3"
fd               = "10.5.2"
cargo-deny       = "0.22.3"
lychee           = "0.24.2"
npm:markdownlint-cli2  = "0.25.0"
npm:oxfmt                = "0.85.0"
pipx             = "latest"
uv               = "0.14.0"
pipx:import-linter   = "2.18"
pre-commit       = "latest"
ripgrep          = "16.0.0"
shellcheck       = "0.12.0"
shfmt            = "3.15.0"
```

> **Note:** `golangci-lint`, `dependency-cruiser`, and `import-linter` are
> omitted here because this project has no Go or TypeScript code. The verify
> script checks for each tool with `require_tool` and skips it if absent.

## 3. Install language-specific config files

Each language has a default config in `.standards/configs/<lang>/`. Copy the
relevant file into your project and customize it.

### Rust

```bash
cp .standards/configs/rust/deny.toml deny.toml
```

- **What it does:** `cargo-deny` checks for yanked crates, license
  compliance, and vulnerable dependencies.
- **Customize:** Adjust `advisories.ignore` for known CVEs. Modify
  `licenses.allow` / `licenses.deny` to match your project's license policy.
- **Run:** `cargo deny check --all-features`

### Go

```bash
cp .standards/configs/go/depguard.yaml .golangci.yaml
```

- **What it does:** `golangci-lint` depguard enforces package-layer rules
  (e.g., deny `go-spew` in production code).
- **Customize:** Replace the sample package paths in each `conf` block with
  your own module paths and forbidden packages.
- **Run:** `golangci-lint run`

### Kotlin

```bash
cp .standards/configs/kotlin/konsist.json buildSrc/konsist.json
```

- **What it does:** Konsist architecture tests enforce layering (domain,
  application, infrastructure) and forbid dependency cycles.
- **Customize:** Replace `com.agentstandards` with your base package
  (e.g., `com.myapp`). Update `layerOrder` if your hierarchy differs.
- **Run:** `./gradlew konsistCheck`

### Python

```bash
cp .standards/configs/python/import-linter.toml importlinter.toml
# or merge into pyproject.toml under [tool.importlinter]
```

- **What it does:** `import-linter` enforces layer boundaries (domain,
  application, infrastructure) and forbids cross-layer imports.
- **Customize:** Replace `myapp` with your root package name. Adjust `layers`
  and `forbidden` module pairs to match your layout.
- **Run:** `lint-imports`

### Elixir

```bash
cp .standards/configs/elixir/boundary.exs config/boundary.exs
```

- **What it does:** Boundary enforces module-level boundaries (domain,
  application, infrastructure) and controls external/internal imports.
- **Customize:** Replace `AgentStandards` with your app prefix. Update `imports`
  lists to match your module naming.
- **Run:** `mix test` (Boundary checks run as part of the test suite)

### TypeScript / JavaScript

```bash
cp .standards/configs/ts/dependency-cruiser.js dependency-cruiser.config.js
```

- **What it does:** `dependency-cruiser` forbids circular dependencies,
  cross-layer imports (domain to infrastructure), and barrel re-export cycles.
- **Customize:** Adjust `from/to` path patterns to match your `src/` directory
  layout. Update `tsConfig.fileName` if your tsconfig is in a non-default
  location.
- **Run:** `npx depcruise src --config dependency-cruiser.config.js \
  --output-type dot`

## 4. Run the standard tasks

All tasks are invoked via `mise run`. Install mise first:

```bash
curl https://mise.run | sh
# or: brew install mise
```

Then run the full PR gate:

```bash
mise run pre-pr
```

This orchestrates:

1. **Git hygiene** — clean working tree, linear history check
2. **pr-contract** — Conventional Commits title validation
3. **verify** — format, lint, type checks, architecture policy, doc drift
4. **test** — shuffled unit/property tests with seed
5. **verify-int** — integration tests (conditional, requires Docker)
6. **agent-guard** — versioned JSON + Markdown receipt of anti-pattern scans
7. **Evidence block** — assembled for PR body

### Task reference

| Task                 | Description                                              |
| -------------------- | -------------------------------------------------------- |
| `bootstrap`          | Initialize `.standards`, validate required files         |
| `verify`             | Fast static checks (format/lint/type, arch, guard, docs) |
| `verify-int`         | Integration / chaos tests (requires Docker)              |
| `arch`               | Architecture policy checks                               |
| `guard`              | Anti-pattern + secret/PII scans                          |
| `docs`               | markdownlint, lychee offline, ADR link checks            |
| `diag`               | Redacted diagnostics bundle                              |
| `test`               | Shuffled unit/property tests with seed                   |
| `agent-guard`        | Versioned JSON + Markdown receipt                        |
| `skills`             | Install/verify foundation skills                         |
| `pre-pr`             | Full PR gate (orchestrates all above)                    |
| `pr-contract`        | Conventional Commits title validation                    |
| `repo-audit`         | Linear main history, signed tag verification             |
| `standards-selftest` | Prove policy holds for current state                     |

The root `CHANGELOG.md` is generated by Release Please, so `docs` excludes it
from oxfmt and markdownlint; offline link checking still includes it.

### Individual task example

```bash
# Run only the architecture check
mise run arch

# Run only the anti-pattern scan
mise run guard

# Run docs linting with auto-fix
STANDARDS_DOCS_FIX=1 mise run docs

# Run the full PR gate
mise run pre-pr
```

## 5. Skills

Core reusable skills live in `.standards/skills/`. Consumers should vendor
them to their own `.agents/skills/` directory so that agent tooling can
discover and load them.

```bash
mkdir -p .agents/skills
cp -r .standards/skills/* .agents/skills/
```

### Available skills

| Skill                 | Purpose                                              |
| --------------------- | ---------------------------------------------------- |
| `adr-author`          | Scaffold and validate Architecture Decision Records  |
| `spec-to-slices`      | Convert a specification into implementation slices   |
| `diff-audit`          | Audit git diffs for violations and policy compliance |
| `runtime-triage`      | Diagnose runtime issues using native collectors      |
| `incident-postmortem` | Structure and run a post-mortem investigation        |
| `perf-bisect`         | Bisect commits that introduce performance regression |
| `pr-author`           | Create a compliant pull request from the template    |

Each skill is versioned in its `SKILL.md`. Consumers may pin to a specific
tag or track the latest release.

## 6. CI / GitHub Actions

Your project should mirror the following files from agent-standards:

### `.github/workflows/verify.yml`

The main CI gate. It runs different jobs depending on the trigger:

- **Push to `main`** → `verify` (fast static checks only)
- **Pull request** → `pre-pr` + `pr-contract` + `repo-audit` (full gate)

Key details:

- Uses token-authenticated `git clone --no-checkout` instead of
  `actions/checkout` in workflows to support SHA-256 object-format repos,
  including private repositories.
- Release Please PRs are recognized only for the GitHub Actions bot on the
  generated main-release branch with the `autorelease: pending` label. They
  still run `pre-pr` and `repo-audit`; only the human PR-body contract is
  skipped.
- Installs mise via the official `mise.run` installer.
- `pr-contract` reads the PR title and body from environment variables
  (`PR_TITLE`, `PR_BODY`) and validates against the template schema.

Copy the workflow file from agent-standards and adjust the `on:` triggers
to match your branch naming convention:

```bash
cp .standards/.github/workflows/verify.yml .github/workflows/verify.yml
```

### `.github/workflows/release-please.yml`

Automates releases via release-please. It watches `main` for conventional
commits and opens release PRs automatically.

```bash
cp .standards/.github/workflows/release-please.yml .github/workflows/release-please.yml
```

This job requires a `GITHUB_TOKEN` (injected automatically) and references
`release-please-config.json` and `.release-please-manifest.json` from the
vendored `.standards/` payload.

### `.github/pull_request_template.md`

The PR template used by `pr-contract` for validation. Consumers must copy
this and ensure every field is filled before opening a PR:

```bash
cp .standards/.github/pull_request_template.md .github/pull_request_template.md
```

### `.github/allowed_signers`

Advisory file listing SSH public keys authorized to sign release tags.
Solo maintainers may skip this; multi-maintainer repos should populate it
and enforce it via branch protection.

```bash
cp .standards/.github/allowed_signers .github/allowed_signers
```

### `.github/dependabot.yml`

Configures automated dependency updates for GitHub Actions and shell
script dependencies. Adjust `package-ecosystem` entries to match your
project's dependency types.

```bash
cp .standards/.github/dependabot.yml .github/dependabot.yml
```

## 7. Other required files

Your project must also include:

- `AGENTS.md` — Agent workflow guidelines (copy from agent-standards or
  customize)
- `REVIEW.md` — Review guidelines (copy from agent-standards or customize)
- `docs/adr/` — Architecture Decision Records directory (use `adr-author`
  skill to scaffold)

## Quick-start checklist

- [ ] Vendor `.standards/` via submodule or snapshot
- [ ] Copy `mise.toml` to project root
- [ ] Copy and customize the language-specific config(s)
- [ ] Vendor skills to `.agents/skills/`
- [ ] Install mise and run `mise run pre-pr`
- [ ] Add `.github/workflows/verify.yml` and `.github/workflows/release-please.yml`
- [ ] Add `.github/pull_request_template.md` and `.github/allowed_signers`
- [ ] Add `.github/dependabot.yml`
- [ ] Add `AGENTS.md`, `REVIEW.md`, `docs/adr/`
