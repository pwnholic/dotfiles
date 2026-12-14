---
description: Gate on placeholder comments that elide code ("... rest of the file") in an edit or write.
condition:
  - '(?i)(?:\/\/|#|\/\*|<!-{2}|-{2})[ \t]*(?:\.{3}|\u2026)[ \t]*\(?(?:rest|remaining|existing|other|unchanged|same|previous|more|omitted|snip|code|implementation|content|methods?|functions?|imports?)\b'
  - '(?im)(?:\/\/|#|\/\*|<!-{2})[ \t]*(?:\.{3}[ \t]*)?(?:rest of (?:the )?(?:file|code|function|class|implementation)|(?:remaining|existing|unchanged|previous) (?:code|content|implementation|methods?|functions?|imports?|lines))(?: (?:here|stays|remains|unchanged|as[- ]is))?[ \t.]*(?:\*\/|-{2}>)?[ \t]*$'
scope: "tool:edit, tool:write"
interruptMode: tool-only
repeatMode: always
---

This write contains an elision placeholder, so it would replace real code with a comment. Write the complete content, or use an edit that touches only the lines that change.
