# Agent Skills Directory

This directory provides easy access to the skills defined in
`.standards/skills/` via symbolic links. Each skill in this
directory points to its canonical location in the standards
payload.

## Structure

```text
.agents/skills/
├── adr-author       → ../.standards/skills/adr-author
├── diff-audit       → ../.standards/skills/diff-audit
├── incident-postmortem → ../.standards/skills/incident-postmortem
├── perf-bisect      → ../.standards/skills/perf-bisect
├── pr-author        → ../.standards/skills/pr-author
├── runtime-triage   → ../.standards/skills/runtime-triage
└── spec-to-slices   → ../.standards/skills/spec-to-slices
```

## Usage

When working on agent projects that consume this standards
repository, reference skills from this directory. The symlinks
ensure the skill definitions stay in sync with the canonical
`.standards/skills/` source.
