---
description: Gate on resolving every merge conflict in a file with one side at once.
condition: '@(?:ours|theirs|base)'
scope: 'tool:write(conflict://\*)'
interruptMode: tool-only
repeatMode: always
---

Bulk resolution applies one side to every conflict hunk. First read each conflict (`read <file>:conflicts`) and confirm the same side is right for all of them. Otherwise resolve hunk by hunk (`conflict://N`) or merge by hand. Never drop the other side's changes without understanding them.
