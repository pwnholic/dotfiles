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

Propagate unexpected failures. Handle only the expected error at its boundary. Explain any deliberate decision to ignore it and ensure cleanup still runs.
