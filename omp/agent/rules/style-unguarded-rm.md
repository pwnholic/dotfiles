---
description: Shell scripts that delete a path built from a variable that may be empty.
condition: '\brm\s+(?:-[a-zA-Z]+\s+)*-[a-zA-Z]*[rR][a-zA-Z]*\s+(?:--\s+)?["'']?\$\{?\w+\}?(?:/[^\s"'']*)?["'']?(?=\s|$)'
globs:
  - '**/*.sh'
  - '**/*.bash'
  - '**/Makefile'
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

Guard variable-derived recursive deletes. Use `set -u` and a nonempty check such as `${DIR:?}`. Verify the resolved target is confined to the intended directory before deletion.
