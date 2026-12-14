---
description: Use when handling time -- timestamps, durations, schedules, time zones, or anything stored, compared, or displayed across time. Clock, UTC, and time-zone discipline.
---

# Clock discipline

- Measure elapsed time with a monotonic clock, never the wall clock: the wall clock jumps with NTP correction, DST shifts, and manual changes, so durations derived from it can be wrong or negative.
- Store, compare, and serialize timestamps in UTC with an explicit zone, and convert to local time only at display boundaries. Never persist naive local time.
- Normalize before comparing: timestamps from different sources are not comparable until they share one clock, one zone, and one unit (seconds vs milliseconds).
- Treat external time input as untrusted: validate range and zone at the boundary, and reject or normalize rather than assume.
- Schedules and retries need an explicit zone and a DST policy; a local-time schedule is ambiguous or nonexistent at DST transitions.
