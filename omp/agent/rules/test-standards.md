---
alwaysApply: true
---

# Test standards

- Assert consumer-visible outcomes, persisted state, emitted events and external requests. Pin wording, order and layout only when contractual.
- Cover shared logic in its owning module. Check caller integration and failure handling separately.
- Preserve assertions protecting real contracts. Fix failures or report conflicts. Never weaken, skip or delete coverage to obtain a pass.
- Cover changed behavior, material risks and edge cases. Prefer a regression test that fails before the fix and passes afterward.
- Isolate fixtures and clean up per test. Control clocks, randomness, network and shared state. Mock external boundaries while exercising the actual code under test.
