---
id: diff-audit
name: Diff Audit
description: Audit git diffs for architecture violations, PII leaks, and policy compliance
disable_model_invocation: true
version: "0.1.0"
tags: [architecture, audit, compliance]
---
# diff-audit Skill

## Purpose

Audit the difference between two git revisions (or between working tree and
base) for architecture violations, PII/secrets leaks, and policy compliance.

## Prerequisites

- Access to git repository history
- Knowledge of the repo's architecture policy (`.standards/arch/policy.toml`)
- Access to `mise run` for validation

## Commands

- `diff-audit` skill - given a range (e.g., `main..HEAD`), report: changed files,
    new suppression directives without ADR exception, new forbidden module
    imports, fan-in threshold breaches, lockfile changes
- `mise run standards_selftest` - prove policy holds for the current state
- `mise run agent_guard` - produce receipt of touched files, suppressed rules, and
    seeds

## Output

- Human-readable diff audit report
- JSON/Markdown receipt embedded in `pre-pr` evidence

## Risks

- Suppression directives added without corresponding ADR exception being detected
- Fan-in increasing above the threshold (8) without ADR justification
- Lockfile (`mise.lock`, language lockfiles) changing without corresponding
    dependency justification

## Notes

- The `diff-audit` skill works in tandem with `pr:contract` to validate PR bodies
- All suppression directives must have an accompanying ADR exception reference
- Lockfile changes are tracked and must be justified in PR body (Risk & rollback
    section)

---
