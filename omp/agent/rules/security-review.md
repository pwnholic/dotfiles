---
description: Use for security reviews and changes to trust boundaries, identity, data or execution.
---

# Security review

Classify each relevant control as safe, fixed, reported or inapplicable.

- Validate external input types, sizes, ranges and formats. Reject malformed values. Bound costly work with limits, deadlines and rate controls.
- Parameterize SQL, pass shell arguments separately, escape HTML for its context and use safe parsers. Never evaluate untrusted data.
- Confine resolved paths including symlinks. Restrict outbound destinations from user input.
- Authenticate callers and enforce object-level authorization server-side. Deny by default.
- Keep secrets in approved stores or environment references. Minimize logged and returned data. Exclude sensitive values from URLs and errors.
- Use vetted cryptographic libraries, secure randomness, appropriate password hashing and verified TLS.
- Review new dependencies with `rule://dependency-check`.

Report severity (critical, high, medium or low), source location, impact and mitigation. Keep verification safe, minimal and authorized.
