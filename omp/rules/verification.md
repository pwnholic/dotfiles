---
description: Use before declaring any change done and when choosing which checks to run. Maps change types to the checks that prove them and defines what the final report must show.
---

# Verification

Find the project's own commands first: `package.json` scripts, `Makefile` or `justfile`, `pyproject.toml`, `Cargo.toml`, `go.mod`, CI workflows (`.github/workflows`), and `CONTRIBUTING.md`. Prefer them over generic tools; they carry the project's flags.

Ladder, cheapest first; widen until the risk you took is covered:

- LSP diagnostics returned by `edit` and `write`.
- Format and lint the touched files.
- Type check: `tsc --noEmit`, `mypy` or `pyright`, `go vet`, `cargo check` or `cargo clippy`.
- Targeted tests: the touched module, then its direct callers.
- Full suite or build: for shared code, public interfaces, build or dependency config, or when targeted runs cannot isolate the change.
- Runtime check: run the program, endpoint, or CLI path you changed when no test exercises it.

Match the checks to the change:

- Refactor: the same tests pass before and after.
- Bug fix: the reproduction fails before and passes after.
- New behavior: the main path and each edge case you handled are exercised.
- Config, CI, build, dependencies: run the step that consumes it.
- Docs: links and code samples still valid.

Rules:

- Verify after the last edit; a check that ran before a later edit proves nothing about the final state.
- Read the output, not just the exit code: skipped tests, "0 tests collected", xfail, and warnings can hide a non-run.
- A failure you did not cause: confirm it also fails without your change, then report it separately with its effect on confidence.
- Final report: each check as command -> result (counts), plus what was not verified and why.
