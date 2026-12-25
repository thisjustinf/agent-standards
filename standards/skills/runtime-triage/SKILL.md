---
id: runtime-triage
name: Runtime Triage
description: Diagnose runtime issues using native collectors and OTel correlation
disable_model_invocation: true
version: "0.1.0"
tags: [diagnostics, debugging, otel]
---
# runtime-triage Skill

## Purpose

Diagnose runtime issues (crashes, hangs, performance degradation) using native
diagnostics and OTel correlation. Includes thread/goroutine/BEAM dump collection
and correlation with trace metadata.

## Prerequisites

- Access to running service instances or crash artifacts (core dumps, logs)
- OTel SDK/agent configured for the runtime
- Native diagnostic tools for the language/runtime (jcmd, pprof, faulthandler,
    etc.)
- Access to `mise run diag` for bundle collection

## Commands

- `mise run diag` - collect redacted diagnostics bundle (thread dumps, goroutine
    stacks, BEAM crash info, OTel correlation)
- `runtime-triage` skill - analyze diagnostics bundle and produce diagnosis report
    with root-cause hypotheses and OTel trace correlations
- `mise run agent_guard` - record diagnostic tool usage in receipt

## Output

- Redacted bundle under `.diag-bundle-<timestamp>/`
- Diagnosis report with root-cause hypotheses
- OTel trace correlation keys (redacted of PII/credentials)

## Risks

- Including unredacted credentials or PII in the diagnostics bundle
- Missing required correlation data (trace IDs, span IDs) due to misconfigured
    OTel
- Attempting to use `/usr/bin/pstack` (not available/portable); this skill uses
    native collectors only

## Notes

- Thread/Goroutine/BEAM crash dumps are collected via runtime-native mechanisms
    only
- OTel correlation covers in-flight requests at the time of the diagnostic capture
- Bundles are read-only; upload/copy as needed for investigation without modifying
    original artifacts
- No `/usr/bin/pstack` dependency; use native collectors (jcmd, pprof,
    faulthandler, etc.)

---
