---
description: Gate on resolving every merge conflict in a file with one side at once.
condition: '@(?:ours|theirs|base)'
scope: 'tool:write(conflict://\*)'
interruptMode: tool-only
repeatMode: always
---

Read every hunk with `read <file>:conflicts`. Apply one side globally only if correct for every hunk. Otherwise resolve individual `conflict://N` entries or merge manually, preserving both sides' intent.
