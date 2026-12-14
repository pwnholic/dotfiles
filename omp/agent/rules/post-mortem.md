---
description: Run after a failure you caused, a reverted or abandoned approach, a regression the user reports, or a check that failed for a non-obvious reason. Produces a blameless root cause and a concrete prevention.
---

# Post-mortem

Blameless and factual. Back each claim with evidence (command, output, file and line); mark unverified links as `[INFERENCE]`.

- Impact: what broke, for whom, since when, and whether it is resolved.
- Timeline: the key actions and observations in order (commands, edits, outputs).
- Root cause: keep asking why until you reach a cause you can act on. Separate the trigger, the root cause, and contributing factors. Classify it: wrong assumption, missing knowledge, skipped or weak check, tool misuse, ambiguous request, or environment drift.
- Detection: why it was not caught earlier, and the cheapest check that would have caught it.
- Fix and prevention: the fix applied, plus one concrete prevention (a test, a check, a pre-mortem item, or a rule). Prefer prevention that is automatic over prevention that relies on remembering.
- Capture: when memory tools are enabled, record the durable lesson with `learn` (no secrets, no transient state). When the mistake is pattern-detectable, propose a TTSR rule (`/omfg`, or a file in `~/.omp/agent/rules/`) for the user to approve; do not write it without approval.

Keep it proportional: three lines for a small slip, the full structure for an incident. Report it to the user; never hide or minimize a failure you caused.
