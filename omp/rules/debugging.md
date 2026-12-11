---
description: Use for a bug, crash, hang, flaky test, or wrong output whose cause is not obvious after one look. A systematic loop from reproduction to a verified root-cause fix.
---

# Debugging

- Reproduce first: get a deterministic failing command or test and record its exact input and output. A bug you cannot reproduce, you cannot claim to have fixed.
- Read all the evidence: the whole error and stack trace, and the first failure in the log; later errors are often consequences.
- Minimize: shrink the input and the code path until every remaining part matters.
- One falsifiable hypothesis at a time: predict what you will observe before you look, and change one variable per experiment.
- Observe instead of guessing: `debug` (breakpoints, stepping, stack, variables) over print statements. For a regression with a known-good revision, `git bisect run` with the reproduction as the test.
- Fix the root cause, not the symptom: ask why the bad state arose, not only where it surfaced. Never catch-and-ignore an error to make it disappear.
- Check for siblings: search for the same pattern elsewhere; fix them if in scope, otherwise report them.
- Verify: the reproduction passes, the relevant suite passes, and (when tests are in scope) a regression test guards the fix.
- Flaky failures: find the source of nondeterminism (time, ordering, shared state, concurrency, network) instead of adding retries or sleeps.
- Stop rule: after three failed hypotheses, step back. Re-read the evidence and question assumptions (versions, config, environment, caches, the test itself). If still stuck, report what you know, what you ruled out, and what you would try next.
- If the cause was your own earlier change, follow `rule://post-mortem`.
