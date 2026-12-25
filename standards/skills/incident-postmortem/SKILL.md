---
id: incident-postmortem
name: Incident Postmortem
description: Structure and run a post-mortem incident investigation
disable_model_invocation: true
version: "0.1.0"
tags: [incident, postmortem, root-cause]
---
# incident-postmortem Skill

## Purpose

Structure and run a post-mortem investigation for production incidents, ensuring
deterministic evidence collection, root-cause analysis, and action items with
owners and deadlines.

## Prerequisites

- Incident timeline and logs
- Access to the incident diagnostics bundle (from `mise run diag`)
- OTel trace data from the incident window
- Stakeholder communication channels

## Commands

- `incident-postmortem` skill - scaffold a post-mortem report with required
    sections: timeline, impact, root cause, action items, recurrence prevention
- `mise run agent_guard` - record post-mortem tool usage in receipt
- `mise run standards_selftest` - prove incident process policy holds (no expired
    quarantines, no secret leaks in records)

## Output

- Post-mortem report document
- Action items with owners and deadlines (≤14 days for fixes, ≤30 days for
    preventative changes)
- Updated incident process documentation

## Risks

- Action items without deadlines or owners
- Recurrence prevention that doesn't address the root cause
- Including sensitive data (credentials, PII) in the post-mortem document

## Notes

- All action items with code/data changes must have a corresponding rollback/repin
    plan
- Incident post-mortems must reference the ADRs that were violated or confirmed
- Quarantine entries must have issue links and reasons; no automatic expiry, but
    expired entries fail `guard`

---
