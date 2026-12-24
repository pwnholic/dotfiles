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

Preview matches before broad replacements. Use `edit` for a precise location and `ast_edit` for structural changes. Check count and samples before resolving. Reject overbroad matches and inspect the final diff.
