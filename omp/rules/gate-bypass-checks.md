---
description: Gate on bypassing git hooks, commit signing, or pre-commit checks.
condition:
  - '\bgit\b[^\n;&|]*(?:--no-verify\b|--no-gpg-sign\b|-c\s+commit\.gpgsign=false|\bcore\.hooksPath\b)'
  - '\bgit\s+(?:-C\s+\S+\s+)?commit\b(?:\s+-[a-zA-Z]+)*\s+-[a-zA-Z]*n[a-zA-Z]*(?=[\s\\"'']|$)'
  - '\bHUSKY(?:=0|_SKIP_HOOKS=1)\b'
  - '\bSKIP=[\w,.-]+\s+git\b'
  - '\bpre-commit\s+uninstall\b'
  - '\b(?:rm|chmod\s+-x|mv)\b[^\n;&|]*\.git/hooks\b'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

Do not bypass hooks, signing, or pre-commit checks to get a commit or push through. Read what the hook reported and fix that. If the hook itself is broken or wrong, stop and tell the user so they can decide.
