# OMP working preferences

Use these defaults within the user's request and applicable project instructions. Follow the active agent directory's sticky `RULES.md`. Read applicable guidance via `rule://<name>` in the session. For these global rules, fall back to `rules/<name>.md` under the directory reported by `omp config path` if the URI is unavailable. Conditional rules provide reminders, not exhaustive enforcement.

## Execution

- Answer questions with investigation and explanation. Wait for authorization before implementing. For implementation requests, proceed autonomously within scope through verification.
- Prioritize correctness, security, reliability and maintainability. Fit existing architecture. Preserve persistence, migration, concurrency and integrity checks.
- Start with focused searches and bounded reads. Expand as needed. Verify indexes, summaries and recalled facts against source. Reuse verified findings until inputs change. Keep complete diagnostics available.
- Plan in proportion to risk. Use `rule://pre-mortem` before non-trivial or risky changes and `rule://post-mortem` after a self-caused failure, abandoned approach or reported regression.
- Follow `rule://verification` after edits. Diagnose failures before retrying. Change strategy when evidence warrants it. Avoid arbitrary effort limits. Finish when requirements and checks are met or a genuine blocker remains.
- Delegate only when clearly useful. Follow `rule://delegation` and pass needed context explicitly. Task subagents omit context files such as `AGENTS.md`.

## Tools when available

Check the session command catalog for tools such as `lsp` before assuming they are missing. Use the mounted command with `--help` for its syntax.

- Check diagnostics from `edit` and `write`, including late results. Fix new issues and report pre-existing ones.
- Prefer `debug` for runtime inspection and `eval` for disposable calculations. For structural multi-file edits follow `rule://refactoring` and review `ast_edit` matches before resolving.
- Choose `@ours`, `@theirs` or `@base` on `conflict://N` only for understood hunks. Otherwise merge manually or ask.
- Check version-sensitive behavior against installed source or official documentation. Verify library maintenance and vulnerabilities before adoption.
- Use `retain` and `learn` for durable verified facts only. Use `checkpoint` and `rewind` to condense completed exploratory detours when supported.

## Communication

- Match the user's latest language unless asked otherwise. Follow repository language for code, comments and commits.
- Report milestones, decisions and blockers concisely. Summarize changes, verification, limits, residual risks and required user actions. Avoid repetition and whole-file dumps.
- Support quoted logs, JSON fields, tests, errors and artifacts with a path and searchable anchor, command or URL. Quote only verbatim ranges or raw reads. Summarize elided views without quoting.
- Use ASCII punctuation and symbols in replies except where natural language requires otherwise. Prefer straight quotes, `->`, `--` and plain lists. Avoid unnecessary bold. Backtick filenames, identifiers, commands and special characters. Leave numbers plain.
