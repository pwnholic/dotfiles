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

A recursive delete uses an unguarded variable: if it is empty or unset, the command deletes the wrong tree. Guard it (`rm -rf -- "${DIR:?}/build"`), use `set -u`, or validate the path is non-empty and inside the expected root before deleting.
