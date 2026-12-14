---
alwaysApply: true
---

# Coding standards

- Read sibling files first and match their structure, naming, error handling, and doc patterns. If an established pattern is wrong, do not add a competing one: fix it everywhere when that is in scope, otherwise follow it and report the problem.
- Clarity over cleverness; keep nesting shallow and functions focused. Keep any unavoidable hack narrow, with a comment saying why it exists and when it can be removed.
- No speculative abstraction: no layers, options, or extension points for a single call site or for callers that do not exist yet.
- In code you touch, delete dead code, unused parameters and imports, debug prints, and commented-out blocks. Never leave stubs, placeholders, or "rest of the code unchanged" elisions in files.
- Prefer early returns; no `else` after a branch that always returns; prefer a lookup table or `switch` over long `if`-`else` chains.
- Imports at the top of the file; no lazy, inline, or conditional imports unless genuinely required.
- Let unexpected errors crash: no defensive `try`-`catch`, fallbacks, or recovery for states that should never occur. Handle expected failures at system boundaries (user input, network, file and external I/O) with specific error types and messages that say what failed and for which input, never including secrets.
- Validate and normalize untrusted input once, at the boundary; inside, rely on types and invariants. No redundant checks: do not re-assert a property that the language, a library, or upstream code already guarantees.
- Release what you acquire (files, sockets, locks, subprocesses, timers) on every path with the language's scoped construct (`with`, `using`, `defer`, RAII, `try`-`finally`). Give network and subprocess calls a timeout.
- Public interfaces (APIs, CLI flags, config keys, stored and wire formats) are contracts: keep them backward compatible unless the user approved a break.
- Doc-comment non-trivial functions, methods, types, and interfaces in the language's doc convention: purpose and contract, plus parameters, return value, and errors when the signature is not self-explanatory.
- Name constants that carry domain meaning; avoid magic numbers, but do not name self-evident literals (no `MS_PER_SEC = 1000`).
- Files you write use ASCII punctuation and symbols (`->`, `--`, straight quotes); do not rewrite existing non-ASCII content.
- In `.md` files: a blank line after each heading (unless it is the last line), and no numbered headings (`## Foo`, not `## 1. Foo`).
