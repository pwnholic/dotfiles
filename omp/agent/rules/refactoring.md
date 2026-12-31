---
description: Use for behavior-preserving renames, moves, extractions and codemods.
---

# Refactoring

- Establish behavior with existing tests and add characterization coverage for risky gaps. Separate behavior changes from restructuring.
- Find symbol references with LSP. Check dynamic strings, reflection, templates, configuration and documentation separately. Protect external callers with a compatible transition or obtain approval.
- Use `ast_edit` when available for structural rewrites. Check counts and representative matches before `resolve`. Use `reject` for overbroad changes.
- Work in independently verifiable steps. Avoid unrelated formatting or reordering.
- Rerun baseline checks and review diagnostics, dead code and aliases. Explain any intentional compatibility shims.
