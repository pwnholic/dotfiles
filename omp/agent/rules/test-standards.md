---
alwaysApply: true
---

# Test standards

- Assert outcomes, not routes: return values, on-disk state, outgoing requests, emitted events. Do not assert intermediates that break on refactor or pass while the outcome is wrong.
- Check results the way a consumer would, not by incidental wording, layout, or ordering. Pin only real contracts (documented syntax, wire format, stored schema).
- Test shared logic once, in the owning module's tests. Callers stub what the shared code touches but never re-assert its output.
- Never weaken, skip, or delete a test or assertion that guards a real contract to make it pass: fix the code or report the conflict.
- Update tests affected by a behavior change; add new tests only when requested or to cover edge cases. For a bug fix, prefer a regression test that fails before the fix and passes after it.
- Keep tests deterministic and isolated: no real network, wall-clock time, or unseeded randomness; no shared mutable state; each test creates and cleans up its own data.
- Mock at system boundaries (network, clock, filesystem, external services), never the code under test.
- A test you could not run is not a passing test: say so.
