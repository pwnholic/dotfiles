---
description: Gate on commands that open an interactive session or never exit, which hang a non-interactive shell.
condition:
  - '(?:"command"\s*:\s*"|[;&|(]\s*|\\n\s*)(?:sudo\s+|exec\s+|env\s+)?(?:vi|vim|nvim|nano|emacs|pico|less|more|man|top(?![ \t]+-[a-zA-Z]*b)|htop|btop|watch|ranger|mc)(?:\s|\\|"|$)'
  - '\btail\b[^\n;&|]*\s(?:-[a-zA-Z]*[fF][a-zA-Z]*|--follow(?:=\w+)?)(?=[\s\\"]|$)'
  - '\bgit\s+(?:-C\s+\S+\s+)?(?:rebase\s+(?:-[a-zA-Z]*i\b|--interactive\b)|add\s+(?:-[a-zA-Z]*[ip]\b|--(?:interactive|patch)\b)|commit\b(?![^\n;&|]*(?:\s-[a-zA-Z]*m|--message|--no-edit|-F\s|--file|-C\s|--amend\s+--no-edit)))'
  - '\b(?:docker|podman)\s+(?:run|exec)\b[^\n;&|]*\s-(?:it|ti)\b'
  - '\bnpm\s+init\b(?![^\n;&|]*(?:-y\b|--yes\b))'
  - '(?:"command"\s*:\s*"|[;&(]\s*|\\n\s*)(?:python3?|node|irb|psql|mysql|sqlite3|redis-cli|mongosh)\s*(?:\\|"|$)'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

This command waits for a human (editor, pager, prompt, REPL, or an endless stream) and will hang the shell. Use the non-interactive form: `git --no-pager`, `-y` or `--yes` flags, `git commit -m`, `tail -n`, a one-shot `-c` or `-e` argument, or pipe the input. For a long-running process, use a background job and read its log.
