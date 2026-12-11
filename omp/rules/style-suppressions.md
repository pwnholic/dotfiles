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

A diagnostic was suppressed. Fix the cause first. If the suppression is truly needed, scope it to one line, name the specific rule or error code, and add a comment saying why it is safe and when it can go. Report it in your summary.
