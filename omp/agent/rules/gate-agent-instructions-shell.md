---
description: Gate on shell commands that overwrite, move, or delete the agent instruction and rule files.
condition: '(?:>>?|\btee\b(?:\s+-a)?|\bsed\s+(?:-[a-zA-Z]+\s+)*-[a-zA-Z]*i|\bperl\s+(?:-[a-zA-Z]+\s+)*-[a-zA-Z]*i|\bmv\b|\brm\b|\btruncate\b)[^\n;&|]*(?:\b(?:AGENTS|CLAUDE|RULES)\.md\b|\bWATCHDOG\.(?:md|yml)\b|(?<![\w.-])\.(?:omp|claude|config/omp/agent)/|(?<![\w./-])(?:\./)?rules/[^\n;&|]*\.md\b)'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

This command may modify agent instructions. Require a direct request covering the affected files in this session. Never change a rule, hook or approval setting to evade a block. Report the blocker.
