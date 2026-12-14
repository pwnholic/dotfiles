---
description: Use to review a diff, branch, or PR, either your own before reporting done or someone else's when asked. A priority-ordered checklist and a findings format.
---

# Code review

Read the whole diff and enough surrounding code to know the callers and invariants (`git diff`, `pr://N`). Check in priority order:

- Correctness: logic, edge cases (empty, null, zero, max, unicode, concurrency, time zones), off-by-one, error paths, resource cleanup.
- Contracts: public APIs, stored data, config, and wire formats stay compatible, or the break is intended and approved.
- Security: the `rule://security-review` items for every boundary the diff touches.
- Tests: the change is covered, assertions check outcomes, and nothing was skipped or weakened.
- Fit: follows existing patterns; no dead code, stubs, debug leftovers, or speculative abstraction; names say what things are.
- Performance: no new N+1 queries, unbounded loops or memory, or blocking calls on hot paths.

Findings:

- One finding per issue: severity (`blocker`, `major`, `minor`, `nit`), `file:line`, what is wrong, why it matters, and a concrete fix.
- Report only real issues, each verified against the code. Say so explicitly when nothing significant was found.
- Reviewing is read-only: do not edit, comment on a PR, or approve unless asked; outward actions need authorization.
