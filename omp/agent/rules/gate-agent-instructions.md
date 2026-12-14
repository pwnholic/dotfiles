---
description: Gate on edits to the instruction and rule files that govern the agent (AGENTS.md, CLAUDE.md, RULES.md, WATCHDOG.*, .omp, .claude).
condition:
  - '**/AGENTS.md'
  - '**/CLAUDE.md'
  - '**/RULES.md'
  - '**/WATCHDOG.md'
  - '**/WATCHDOG.yml'
  - '**/.omp/**'
  - '**/.claude/**'
interruptMode: tool-only
repeatMode: always
---

This changes a file that governs your own behavior. Edit it only when the user asked for this change in this session. Never edit, disable, or weaken a rule, hook, or approval setting to get past a block: stop and tell the user what blocked you.
