---
description: Gate on shell commands that overwrite, move, or delete the agent instruction and rule files.
condition: '(?:>>?|\btee\b(?:\s+-a)?|\bsed\s+(?:-[a-zA-Z]+\s+)*-[a-zA-Z]*i|\bperl\s+(?:-[a-zA-Z]+\s+)*-[a-zA-Z]*i|\bmv\b|\brm\b|\btruncate\b)[^\n;&|]*(?:\b(?:AGENTS|CLAUDE|RULES)\.md\b|\bWATCHDOG\.(?:md|yml)\b|(?<![\w.-])\.(?:omp|claude)/)'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

This command changes a file that governs your own behavior. Do it only when the user asked for this change in this session. Never edit, disable, or weaken a rule, hook, or approval setting to get past a block: stop and tell the user what blocked you.
