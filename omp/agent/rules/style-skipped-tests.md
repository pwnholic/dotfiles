---
description: Tests skipped, focused, ignored, or marked expected-failure in an edit or write.
condition:
  - '\b(?:describe|it|test|context|suite)\.(?:skip|only)\b'
  - '(?<![\w.])(?:xit|xdescribe|xtest|fit|fdescribe)\s*\('
  - '@pytest\.mark\.(?:skip|xfail)\b'
  - '\bpytest\.(?:skip|xfail)\('
  - '@unittest\.skip\b'
  - '\bt\.Skip(?:f|Now)?\('
  - '#\[ignore(?:\s*=|\])'
  - '@(?:Disabled|Ignore)\b'
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

Restore unintentionally skipped, focused or ignored tests. Fix the cause. Document any necessary exception with a reason and tracking reference, and report it separately from passing checks.
