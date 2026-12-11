---
description: "Use for behavior-preserving restructuring: renames, moves, extractions, splitting files, reshaping an API, and multi-file codemods."
---

# Refactoring

- Never mix a refactor with a behavior change. If you find a bug on the way, note it and finish the refactor first (or ask).
- Pin behavior first: run the existing tests. If the code is untested and risky, add characterization tests of its current behavior before changing it.
- Small steps, each verifiable: after every step the code builds and the tests pass.
- Find every reference before changing a symbol: `lsp` references or rename, plus `grep` for dynamic uses (strings, reflection, config, templates, docs). Public symbols may have callers outside the repository: keep a deprecated alias or ask.
- Structural many-file edits: `ast_edit`. Review the replacement count and samples before `resolve`; `reject` anything broader than intended.
- Keep the diff reviewable: no reformatting or reordering of code you did not otherwise change.
- Done means: the same tests pass, no new diagnostics, and no leftover dead code or aliases unless deliberate and reported.
