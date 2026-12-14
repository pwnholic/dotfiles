---
description: Non-ASCII punctuation (dashes, curly quotes, arrows, bullets, ellipsis, non-breaking space) written into a file.
condition: '[\u00A0\u2010-\u2015\u2018-\u201F\u2022\u2026\u2190-\u21FF]'
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

New text contains non-ASCII punctuation. In your next edit, replace it with ASCII: `--` or `-` for dashes, straight quotes, `->` for arrows, `*` or `-` for bullets, `...` for ellipsis, a plain space for a non-breaking space. Keep it only when the character was already in the file, the content requires it (translations, copy in another language, tests of Unicode handling), or the file's existing convention uses it.
