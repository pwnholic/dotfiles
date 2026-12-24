---
description: Use after a self-caused failure, abandoned approach, reported regression or unexplained failed check.
---

# Post-mortem

Keep small incidents brief. For larger failures document the sequence, affected users or data, duration, current impact and recovery.

- Cite commands, results or source locations. Mark inferences and separate the trigger from the underlying cause.
- Identify the assumption, missing information, missed check, tool error, ambiguity or environment drift that allowed the failure.
- Explain the correction, evidence of recovery and the cheapest earlier detection or automated prevention.
- Report failures to the user. Save only durable, verified, non-sensitive lessons with `learn` when enabled. Propose repeatable TTSR checks for approval before adding them.
