---
description: Gate on adding a new third-party dependency; run the dependency check first.
condition:
  - '\b(?:npm\s+(?:install|i|add)|pnpm\s+(?:add|install|i)|bun\s+(?:add|install|i)|yarn\s+add)\s+(?:-[-\w=]+\s+)*@?[A-Za-z][\w./@-]*'
  - '\b(?:pip3?\s+install|uv\s+pip\s+install)\s+(?!(?:-r|-e|-c|--requirement|--editable|--constraint)\b)(?:--?(?!(?:r|e|c|requirement|editable|constraint)\b)[\w-]+(?:=\S+)?\s+)*[A-Za-z][\w.\[\],=<>~!-]*'
  - '\b(?:uv\s+add|poetry\s+add|pipenv\s+install|cargo\s+add|bundle\s+add|composer\s+require)\s+(?:-[-\w=]+\s+)*[A-Za-z][\w./@:-]*'
  - '\b(?:gem\s+install|cargo\s+install)\s+(?:-[-\w=]+\s+)*[A-Za-z][\w.-]*'
  - '\bgo\s+(?:get|install)\s+(?:-\w+\s+)*[\w.-]+\.[a-z]{2,}/'
  - '\bdotnet\s+add\s+(?:\S+\s+)?package\s+\w'
scope: tool:bash
interruptMode: tool-only
repeatMode: after-gap
---

This adds a third-party dependency. Read `rule://dependency-check` first: is it needed (standard library or an existing dependency), maintained, free of known vulnerabilities (OSV or NVD), and acceptably licensed? Pin the version the project's way. If the user named this package, or you already ran the check, run the same command again.
