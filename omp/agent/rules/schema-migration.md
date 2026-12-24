---
description: Use for migrations, backfills and persisted or serialized format changes.
---

# Schema and data migration

- Start with `rule://pre-mortem`. Establish a tested reversal or explain irreversibility before execution. Obtain explicit approval for shared or production data and show generated SQL first when available.
- Expand compatibly, support old and new readers and writers during rollout, backfill, verify, then retire the old format in a later change.
- Estimate locks and transaction duration for the actual engine and table size. Validate existing data before enforcing constraints.
- Batch large updates and deletes. Make backfills idempotent, resumable and observable.
- For files requiring atomic replacement, finish a temporary file in the destination directory before renaming it over the target.
- Test up, down and up again on a realistic isolated fixture when reversible. Compare counts and invariants, including recovery from partial progress.
