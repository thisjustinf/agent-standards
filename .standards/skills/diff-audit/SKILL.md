---
id: diff-audit
name: Diff Audit
description: Audit git diffs for architecture violations, PII leaks, and policy compliance
disable_model_invocation: true
version: "0.1.0"
tags: [architecture, audit, compliance]
---

# diff-audit

Audit git diffs for architecture violations, PII leaks, and policy compliance.

## Purpose

Review code changes against repository policies before they are committed or merged.

## Workflow

1. Run the diff-audit skill on the target branch or commit range
2. Review generated audit report for violations
3. Address any flagged issues before proceeding

## Checks Performed

- Architecture policy violations (forbidden patterns, dependency rules)
- PII/credential/secrets in code or comments
- Naming convention compliance
- Missing documentation or tests
- Dependency policy violations

## Integration

- Run before opening PRs: `mise run agent-guard`
- CI enforcement via `pre-pr` gate
- Suppression directives require ADR exception

## Verification

- Run `mise run guard` for full policy scan
- Run `mise run verify` for fast static checks
