---
description: Lint, type-check, or coverage suppressions added to code.
condition:
  - '@ts-(?:ignore|nocheck|expect-error)\b'
  - '\beslint-disable(?:-next-line|-line)?\b'
  - '\bbiome-ignore\b'
  - '\btype:\s*ignore\b'
  - '#\s*pyright:\s*ignore\b'
  - '#\s*noqa\b'
  - '#\s*pylint:\s*disable\b'
  - '//\s*nolint\b'
  - '#!?\[allow\('
  - '@SuppressWarnings\b'
  - '\bistanbul\s+ignore\b'
  - '#\s*pragma:\s*no cover\b'
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

Fix the cause of the diagnostic. If suppression is essential, limit it to the affected line and rule. Document why it is safe and when to remove it. Disclose the exception.
