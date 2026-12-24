---
description: Use for crashes, hangs, flaky tests and unexpected results.
---

# Debugging

1. Capture a reproducible input, command and observed failure. Read the first error and complete stack before interpreting secondary failures.
2. Minimize the reproduction. For regressions with a known good revision, consider automated bisection in an isolated checkout.
3. Predict a falsifiable result, vary one factor and inspect state with the debugger when available. Trace flaky behavior to timing, order, randomness or shared state.
4. Fix the cause without hiding errors, adding arbitrary sleeps or relying on retries. Look for similar failures and report any outside scope.
5. Repeat the reproduction and relevant tests. Prefer a failing-then-passing regression test. State any reproduction gap.

When evidence contradicts repeated hypotheses, revisit versions, configuration, environment and caches. If blocked, report observations, exclusions and the next useful experiment. Apply `rule://post-mortem` to self-caused failures.
