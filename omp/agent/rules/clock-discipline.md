---
description: Use for timestamps, durations, retries and schedules.
---

# Clock discipline

- Measure elapsed time with a monotonic clock. Wall time can jump.
- Validate incoming timestamps, ranges, units and zones. Normalize to a common clock, zone and precision before comparison.
- Persist and exchange instants in UTC with an explicit zone. Convert at display boundaries.
- Preserve the intended local zone of recurring schedules. Define how to handle skipped and repeated times at DST transitions. Distinguish absolute deadlines from retry delays.
