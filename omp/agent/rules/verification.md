---
description: Use to select checks and before reporting completion.
---

# Verification

Find project commands in manifests, build files, CI and contributor docs. Start with edit diagnostics, formatting and lint, then type checks, focused tests and affected callers. Widen to builds and full suites for shared interfaces, dependencies, build changes or unresolved risk.

- Refactors should preserve baseline results.
- Bug fixes should turn a reproduction from failing to passing.
- Features need main-path and edge-case coverage.
- Exercise the consumer for configuration, CI and build changes. Run the changed path directly when tests miss it.
- Check documentation links and examples.

Verify the final revision. Inspect warnings, collection counts, skips and expected failures as well as exit status. Confirm suspected pre-existing failures against a safe baseline when possible. Report each command, outcome, counts, omissions and effect on confidence.
