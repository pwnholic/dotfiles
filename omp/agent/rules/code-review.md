---
description: Use when reviewing a diff, branch or pull request.
---

# Code review

Read the complete diff and relevant callers, contracts and tests. Keep review read-only unless asked to edit. Posting or approving requires explicit authorization.

Check in order.

1. Correctness, including empty and boundary values, Unicode, time, concurrent access, failure paths and cleanup.
2. Compatibility of APIs, CLI, configuration, stored data and wire formats.
3. Every affected trust boundary using `rule://security-review`.
4. Tests that prove behavior and preserve previous guarantees.
5. Consistency with local patterns, clear names, unnecessary code, stubs and debugging leftovers.
6. Repeated queries, unbounded work or storage, and blocking hot paths.

Report verified findings in severity order. Give each issue a severity (blocker, major, minor or nit), file and line, impact, and concrete fix. State when no significant issue was found and identify coverage gaps.
