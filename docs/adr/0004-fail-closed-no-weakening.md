# 0004-fail-closed-no-weakening

## Status: Accepted

## Scope

Policy checks, exceptions, and enforcement behavior.

## Context

Missing tools/rules and relaxed baselines must fail closed; deviations allowed
only via ADR exceptions.

## Decision

- `verify` must fail if any configured tool or rule file is missing
- `guard` must fail on suppression directives without ADR exception
- Exception entries require both an ADR link and (where applicable) an expiry date
- Fan-in threshold tightening requires a new ADR; never weakening existing rules
  to pass `verify`

## Consequences

- **Good**: Fail-closed guarantees, deviations are visible and documented
- **Bad**: Requires discipline to add ADRs for legitimate exceptions; no "quiet"
  relaxations

**Related**: `scripts/core/verify.sh`, `scripts/core/guard.sh`, `pr-contract`,
`standards-selftest`

## Supersedes

none

## Superseded by

none
