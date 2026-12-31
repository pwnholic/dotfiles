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

Keep hooks, signing and pre-commit checks enabled. Diagnose the reported failure. If the check itself is broken, explain the problem and ask before changing it.
