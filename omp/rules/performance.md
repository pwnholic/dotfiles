---
description: Use for performance work, or when a change may affect latency, throughput, memory, or cost at real scale (hot paths, loops over data, queries, caching).
---

# Performance

- Measure before changing: a benchmark or profile on realistic data sizes, with the baseline recorded (command, numbers, environment).
- Find the real bottleneck (profiler, `EXPLAIN` query plan, timing breakdown); do not optimize by guess.
- Prefer algorithmic and I/O wins (complexity, N+1 queries, batching, indexes, avoiding repeated work) over micro-optimizations.
- A cache needs an invalidation rule, a size bound, and a measured win; otherwise it is a bug source.
- Re-measure with the same benchmark and conditions, and report before -> after with variance. Keep the change only if the win is real and the code stays clear.
- Correctness first: the relevant test suite still passes.
