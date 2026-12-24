---
description: Non-ASCII punctuation (dashes, curly quotes, arrows, bullets, ellipsis, non-breaking space) written into a file.
condition: '[\u00A0\u2010-\u2015\u2018-\u201F\u2022\u2026\u2190-\u21FF]'
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

Use ASCII punctuation for new text where appropriate. Prefer straight quotes, `--`, `->`, `...` and ordinary spaces. Preserve existing conventions, translations, Unicode tests and required characters.
