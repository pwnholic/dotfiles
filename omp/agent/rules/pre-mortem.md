---
description: Run before risky or non-trivial changes (migrations, schemas, auth, concurrency, data deletion, public APIs, CI or deploy config, multi-file refactors) to find failure modes before the first edit.
---

# Pre-mortem

Assume the change has already shipped and failed. Before the first edit, write down:

- Failure modes: the 3 to 5 most plausible ways it breaks. Walk this list: data loss or corruption; compatibility with existing callers, stored data, and clients; concurrency and ordering; security and permissions; performance at real scale; partial failure midway (what state is left behind); rollback; environment differences (OS, versions, config, time zones).
- Blast radius: who or what is affected if each one happens, and whether it is reversible.
- Mitigations: for each mode, the design choice or check that prevents or detects it (a test, a guard at a boundary, a dry run, a backup, a feature flag, an idempotent step, a smaller first step).
- Exit criteria: the observable results that prove the change works (link them to `rule://verification`), and the signal that should stop the work.
- Assumptions: what you are taking on faith; verify the cheap ones now.

Keep it to a few lines per item. When a failure mode is irreversible or touches real data, show the pre-mortem to the user and wait for approval before editing; otherwise fold the mitigations into the plan and proceed. When delegating, pass the relevant mitigations into each subagent assignment.
