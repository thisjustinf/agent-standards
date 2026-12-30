---
id: incident-postmortem
name: Incident Postmortem
description: Structure and run a post-mortem incident investigation
disable_model_invocation: true
version: "0.1.0"
tags: [incident, postmortem, root-cause]
---

# incident-postmortem

<!-- markdownlint-disable MD013 -->

Structure and run a post-mortem incident investigation.

## Purpose

Guide the creation of thorough, blameless incident post-mortems that drive actionable improvements.

## Workflow

1. Initiate post-mortem with incident timeline and impact
2. Conduct root cause analysis using structured questions
3. Document contributing factors and timeline
4. Generate actionable follow-up items with owners and deadlines
5. Validate completeness against incident response checklist

## Output Format

- Executive summary
- Timeline of events
- Root cause analysis
- Impact assessment
- Action items with owners
- Lessons learned

## Principles

- Blameless culture: focus on system factors, not individuals
- Actionable: every finding must produce a concrete follow-up
- Timely: post-mortems should be completed within 5 business days
- Shared: distribute findings to relevant stakeholders

## Verification

- Use `mise run diag` for diagnostic data collection
- Include OTel correlation data in the report
