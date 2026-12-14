---
description: Judged. Test code whose assertions would pass whatever the code under test does, or that swallows failures.
condition: '(?i)\b(?:expect|assert|should|toBe|toEqual|ok)\b'
question: "Does this test code contain an assertion that would pass no matter what the code under test returns (only checking that a value is defined or truthy, that nothing threw, or that a mock was called), or does it catch and swallow an exception inside the test?"
globs:
  - '**/*.test.*'
  - '**/*.spec.*'
  - '**/test_*.py'
  - '**/*_test.py'
  - '**/*_test.go'
  - '**/tests/**'
  - '**/__tests__/**'
scope: "tool:edit, tool:write"
repeatMode: after-gap
---

A test assertion is too weak to catch a regression. Assert the actual outcome (the return value, the stored state, the outgoing request), not that something exists or did not throw. Never catch an exception inside a test to hide a failure. See `rule://test-standards`.
