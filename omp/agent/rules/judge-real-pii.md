---
description: Judged. Test fixtures, seed data, snapshots, or test code that appear to embed real personal data (emails, phone numbers, identifiers) instead of synthetic values.
condition: '[\w.+-]+@[\w.-]+|\+?\d[\d\s().-]{6,}\d'
question: "Does this file contain personal data that looks real (a genuine-looking email address, phone number, government or account identifier, or a person's name tied to contact details or an address) rather than synthetic values from a fake-data generator or obviously fictional placeholders?"
globs:
  - '**/fixtures/**'
  - '**/seeds/**'
  - '**/testdata/**'
  - '**/*.test.*'
  - '**/*.spec.*'
  - '**/test_*.py'
  - '**/*_test.py'
  - '**/*_test.go'
  - '**/tests/**'
  - '**/__tests__/**'
  - '**/*.snap'
  - '**/__snapshots__/**'
scope: "tool:edit, tool:write"
repeatMode: after-gap
---

Use fictional people, synthetic identifiers and reserved example domains in fixtures. Avoid production exports, real contacts and genuine records. Report any existing exposure and require removal before commit.
