---
alwaysApply: true
---

# Coding standards

- Match sibling code, naming, documentation and error conventions. Flag flawed patterns and correct them consistently when in scope. Avoid speculative layers and options.
- Prefer focused functions, shallow nesting, early returns and clear dispatch. Keep imports at the top unless conditional loading is necessary. Name meaningful domain constants.
- Keep public APIs, CLI, configuration, persistence and wire contracts compatible unless a break is approved.
- Validate untrusted input at boundaries. Rely on established invariants internally. Handle expected failures specifically with useful, sanitized context. Propagate unexpected errors to the appropriate boundary.
- Release files, sockets, locks, subprocesses and timers on every path using scoped cleanup. Bound network and subprocess waits.
- Document non-trivial contracts, errors and constraints in the language's conventions. Explain unavoidable workarounds and their removal conditions.
- Remove obsolete code, unused imports, debug output and placeholders within scope. Write complete implementations.
- Use ASCII punctuation in new text unless existing conventions, translations or required literals dictate otherwise. In Markdown leave a blank line after headings and avoid numbered headings.
