---
id: perf-bisect
name: Perf Bisect
description: Bisect commits that introduce performance regression with deterministic timing
disable_model_invocation: true
version: "0.1.0"
tags: [performance, bisect, reproducibility]
---

# perf-bisect

<!-- markdownlint-disable MD013 -->

Bisect commits that introduce performance regression with deterministic timing.

## Purpose

Identify the exact commit that introduced a performance regression using binary search over the commit history.

## Workflow

1. Define the performance metric and baseline
2. Run `perf-bisect` with the range of commits to search
3. Review the bisect result to identify the regression commit
4. Analyze the diff of the regression commit

## Requirements

- Deterministic test: the benchmark must produce consistent results
- Sufficient commit range: at least 3 commits between baseline and regression
- Proper environment: benchmarks run in isolated, consistent environment

## Output

- The commit that introduced the regression
- Performance delta comparison
- Suggested mitigation strategies

## Verification

- Re-run benchmarks on the identified commit to confirm
- Validate the fix resolves the regression
