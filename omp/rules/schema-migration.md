---
description: Use for database schema changes, data backfills, and changes to stored or serialized formats (tables, document shapes, cache keys, files on disk, message schemas).
---

# Schema and data migration

- Run `rule://pre-mortem` first. The irreversible failure modes are data loss and a deploy window where old and new code disagree about the data.
- Expand, migrate, contract: add new structures in a backward-compatible way, ship code that reads both and writes both, backfill, and remove the old structure in a later change. Never rename or drop in the same change that starts using the replacement.
- Every migration has a tested down path, or an explicit note that it is irreversible and why, shown to the user before it runs.
- Backfills are idempotent, batched, resumable, and report progress; no unbounded `UPDATE` or `DELETE` on a large table in one transaction.
- Know the locks: what this DDL locks on this database at this table size (column with a default, index without `CONCURRENTLY`, type changes).
- Validate new constraints (`NOT NULL`, unique, foreign keys) against existing data before adding them.
- Files that must never appear half-written (state, indexes, manifests, exports) go to a temporary path in the same directory and are renamed onto the target: rename replaces the target atomically, so readers see the old or the new file, never a partial one, and staying in one directory avoids cross-filesystem rename failures. Never write such files in place.
- Test on a fixture or copy with realistic data: run up, down, and up again, then check row counts and invariants.
- Never run a migration against shared or production data without explicit approval. Show the generated SQL first when the tool can produce it.
