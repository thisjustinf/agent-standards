---
id: perf-bisect
name: Perf Bisect
description: Bisect commits that introduce performance regression with deterministic timing
disable_model_invocation: true
version: "0.1.0"
tags: [performance, bisect, reproducibility]
---
# perf-bisect Skill

## Purpose

Perform bisection-driven performance regression testing. Bisect commits that
introduce performance degradation, measure with deterministic timing, and report
seeds for reproducibility.

## Prerequisites

- Access to performance measurement tools (benchmarks, profilers)
- Deterministic test environment (seeded RNG, injected clocks)
- Baseline performance numbers
- Git history access

## Commands

- `perf-bisect` skill - given a range of commits, bisect for performance
    regression, measure timing, print `TEST_SEED=<seed>` for reproducibility
- `mise run test` - run the deterministic test suite with printed seed
- `mise run agent_guard` - record bisection tool usage in receipt

## Output

- Commit range that introduced the performance regression
- Before/after performance numbers with seed for reproducibility
- Reproduction command: `TEST_SEED=<seed> mise run test`

## Risks

- Non-deterministic test results masking the regression
- Bisect range too large; requires narrowing first
- Performance numbers affected by external factors (CPU load, network)

## Notes

- Test suite must be deterministic (shuffled with printed seed, no retries)
- `TEST_SEED` must be captured from `mise run test` and included in bisect reports
- Performance tests must not rely on ambient wall-clock time; use injected clock
    port

---
