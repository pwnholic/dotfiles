---
description: Judged. A reply that claims a check passed, a bug is fixed, or the work is done without saying which command ran and what it reported.
condition: '(?i)\b(?:all (?:the )?tests? (?:now )?(?:pass|passed|passing)|tests? (?:now )?pass(?:es|ed)?|(?:build|lint|typecheck|type-check|compile[sd]?) (?:now )?(?:succeeds|succeeded|passes|passed|is clean|clean)|(?:fixed|resolved|works now)|everything (?:works|is working)|verified)\b'
question: "Does this reply state that a test, build, lint, or other check passed, or that something is fixed or verified, without naming the command that was run and what it reported?"
scope: text
repeatMode: after-gap
---

Identify the exact command and observed result behind each success claim. If verification is missing, run the relevant check or clearly state the gap.
