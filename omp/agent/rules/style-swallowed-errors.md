---
description: Empty catch blocks, except-pass, empty promise catches, rescue nil, or empty Go error checks that silently swallow errors.
condition:
  - 'catch\s*(?:\([^)]*\))?\s*\{\s*\}'
  - '(?m)^[ \t]*except\b[^:\n]*:[ \t]*(?:\n[ \t]*)?pass\b'
  - 'if\s+err\s*!=\s*nil\s*\{\s*\}'
  - '\.catch\(\s*(?:\(\s*\w*\s*\)|\w*)\s*=>\s*(?:\{\s*\}|null\b|undefined\b|void 0\b)\s*\)'
  - '\brescue\s+nil\b'
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

An error is swallowed silently. Let unexpected errors propagate. If the failure is expected at a system boundary (user input, network, file or external I/O), catch only that specific error and add a short comment saying why it is safe to ignore or how it is handled.
