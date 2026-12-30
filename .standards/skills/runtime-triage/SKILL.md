---
id: runtime-triage
name: Runtime Triage
description: Diagnose runtime issues using native collectors and OTel correlation
disable_model_invocation: true
version: "0.1.0"
tags: [diagnostics, debugging, otel]
---

# runtime-triage

<!-- markdownlint-disable MD013 -->

Diagnose runtime issues using native collectors and OTel correlation.

## Purpose

Systematically diagnose production runtime issues by collecting diagnostics data and correlating with observability traces.

## Workflow

1. Collect runtime diagnostics using native collectors
2. Correlate with OpenTelemetry traces
3. Analyze memory, CPU, and I/O patterns
4. Generate triage report with findings and recommendations

## Data Collection

- Memory dumps and heap analysis
- CPU profiling data
- I/O and network metrics
- Thread/stack traces
- OTel correlation IDs

## Output

- Root cause hypothesis
- Supporting evidence from diagnostics
- Recommended remediation steps
- Follow-up investigation items

## Constraints

- Redact all PII, credentials, and secrets in outputs
- Use synthetic values for sensitive data
- Include OTel correlation for traceability
- Do not include `/usr/bin/pstack` in diagnostics

## Verification

- Run `mise run diag` for redacted diagnostic bundle
- Cross-reference with OTel dashboards
