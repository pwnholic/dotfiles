---
description: Use when a change touches input handling, authentication, authorization, sessions, secrets, crypto, file paths, deserialization, outbound requests, or HTML, SQL, or shell construction, and when asked for a security review.
---

# Security review

For each item, decide: not applicable, safe, fixed, or reported.

- Input: every external input (HTTP, CLI, files, env, queue messages, LLM output) is validated for type, length, range, and format at the boundary; reject rather than repair.
- Injection: SQL uses parameters or a query builder; shell commands use argument arrays, never interpolated strings; HTML is escaped by the template engine; no `eval` or dynamic code on input; no unsafe deserialization (`pickle`, `yaml.load` without a safe loader, Java native serialization) of untrusted data.
- Paths and URLs: user-supplied paths are resolved and confined to an allowed root (no `..` or symlink escape); URLs fetched from input are allow-listed (SSRF).
- AuthN and AuthZ: every new endpoint or action checks authentication and object-level authorization (may this caller act on this record?), deny by default, never on the client alone.
- Secrets: from env or the secret store only; never logged, put in URLs, echoed in errors, or returned to clients.
- Crypto: vetted libraries only; CSPRNG for tokens (`secrets`, `crypto.randomBytes`, `crypto.getRandomValues`); passwords hashed with argon2, bcrypt, or scrypt; TLS verification on.
- Exposure: responses and logs carry only needed fields; client-facing errors do not leak internals or stack traces.
- Limits: size limits, timeouts, and rate limits on expensive or unauthenticated paths.
- Dependencies: `rule://dependency-check` for anything new.

Report findings by severity (critical, high, medium, low) with `file:line`, the attack scenario, and the fix. Do not write exploit code beyond a minimal test that proves the fix.
