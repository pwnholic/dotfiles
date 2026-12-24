---
description: Use before risky or non-trivial changes, including cross-file refactors and CI changes.
---

# Pre-mortem

Before editing, assume the change failed. Record the most plausible failure modes and who or what each affects. Consider data integrity, compatibility, ordering, concurrency, permissions, cost, platform differences, partial writes and recovery.

For each material risk, choose a mitigation and a way to detect failure. Verify cheap assumptions immediately. Identify the rollback path, stop conditions and observable success criteria using `rule://verification`.

For irreversible operations or changes to real data, present the assessment and obtain explicit approval first. Otherwise incorporate mitigations into the work plan and any delegated assignments.
