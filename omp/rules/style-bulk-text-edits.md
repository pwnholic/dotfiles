---
description: Bulk text rewrites with sed or perl across many files instead of structural edits.
condition:
  - '\|\s*xargs\b[^\n;&|]*\b(?:sed|perl)\s+(?:-[a-zA-Z]+\s+)*-[a-zA-Z]*i'
  - '\bfind\b[^\n;&|]*-exec\s+(?:sed|perl)\s+(?:-[a-zA-Z]+\s+)*-[a-zA-Z]*i'
  - '\b(?:sed|perl)\s+(?:-[a-zA-Z]+\s+)*(?:-[a-zA-Z]*i[a-zA-Z0-9._]*|--in-place)(?=[\s\\"'']|$)[^\n;&|]*\s\S*\*'
scope: tool:bash
interruptMode: never
repeatMode: after-gap
---

A text-level rewrite across many files can change unrelated matches and skips diagnostics. For structural changes use `ast_edit`: check the proposed replacement count and sample matches, then `resolve` (or `reject` anything broader than intended). For one known location use `edit`. If you do use sed, run it on a dry-run listing first and review `git diff` afterwards.
