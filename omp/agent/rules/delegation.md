---
description: Use before spawning subagents (`task`) or splitting work in parallel. When to delegate and how to write an assignment a subagent can finish without guessing.
agents: main
---

# Delegation

- Delegate when parts are independent and large enough to pay for the handoff; do small or tightly coupled work yourself.
- Split by files or modules; never two writers on the same file at once.
- Each assignment states: the goal; the context the worker needs (paths, findings so far, decisions made); scope and non-goals; constraints (no commits or outward actions, approval rules, relevant pre-mortem mitigations); acceptance criteria and the checks to run; and the report format (changes, checks with results, open issues).
- Subagents receive `RULES.md` and `rules/` but not `AGENTS.md`: restate any AGENTS-only expectation the task depends on.
- Subagents cannot ask the user: tell them to stop and report anything that needs approval.
- Treat a subagent report as a claim: review its diff and re-run the key check before you rely on it.
