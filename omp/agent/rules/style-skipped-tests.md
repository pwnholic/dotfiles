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

A test was skipped, focused, or marked as an expected failure. Restore it before finishing: fix the code or the test. If it must stay skipped, add a comment with the reason and a tracking reference, and report it to the user. A skipped test is not a passing test.
