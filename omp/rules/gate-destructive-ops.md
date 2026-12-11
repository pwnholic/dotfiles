---
description: Gate on hard-to-reverse shell operations (git history and worktree discards, recursive deletes of broad targets, database drops).
condition:
  - '\bgit\s+(?:-C\s+\S+\s+)?(?:reset\s+--hard|clean\s+-[a-zA-Z]*f|checkout\s+(?:--\s|\.(?![\w/]))|restore\s+(?!--staged\b)|stash\s+(?:drop|clear)|branch\s+-D|rebase\b|filter-branch|filter-repo|reflog\s+expire|update-ref\s+-d)'
  - '\bgit\s+push\b[^\n]*(?:--force\b|--force-with-lease\b|\s-f\b|--delete\b|\s:[\w/.-]+)'
  - '\brm\s+(?:-[a-zA-Z]+\s+)*-[a-zA-Z]*[rR][a-zA-Z]*\s+(?:-[a-zA-Z]+\s+)*(?:--\s+)?(?:\\?["''])?(?:/(?:bin|boot|dev|etc|home|lib|media|mnt|opt|proc|root|sbin|srv|sys|usr|var)(?![\w.-])|/(?![\w.-])|~|\$\{HOME\}|\$HOME|\.\.|\*|\.(?![\w.-]|/[\w.-]))'
  - '\bfind\b[^\n;&|]*\s-delete\b'
  - '(?i)\b(?:drop\s+(?:table|database|schema)|truncate\s+(?:table\s+)?[\w.]|delete\s+from\s+[\w.]+\s*(?:;|\\|$)|dropdb\b|flushall\b|flushdb\b)'
  - '\bdocker\s+(?:system\s+prune|volume\s+(?:prune|rm)|compose\s+down\b[^\n]*(?:-v\b|--volumes\b))'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

This command destroys work or data that may not be recoverable. Run it only if the user explicitly asked for it, or if it touches only files you created in this session (build output, throwaway scripts). Otherwise stop and ask (with `ask` when available), stating what would be lost and how it could be recovered. Never use it to discard changes you did not make.
