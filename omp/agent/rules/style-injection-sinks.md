---
description: Injection and unsafe-execution sinks (shell strings, unsafe deserialization, HTML injection, dynamic code, SQL built from strings).
condition:
  - '\bsubprocess\.\w+\([^)]*\bshell\s*=\s*True'
  - '\bos\.(?:system|popen)\('
  - '\bpickle\.loads?\('
  - '\byaml\.load\((?![^)]*Loader\s*=\s*(?:yaml\.)?C?SafeLoader)'
  - '\b(?:inner|outer)HTML\s*='
  - '\bdangerouslySetInnerHTML\b'
  - '\bdocument\.write\('
  - '(?<![\w.])eval\('
  - '\bnew\s+Function\('
  - '\b(?:exec|execSync)\(\s*\x60[^\x60]*\$\{'
  - '(?i)\bf["''](?:select|insert|update|delete)\b[^"'']*\{'
  - '(?i)\x60(?:select|insert|update|delete)\b[^\x60]*\$\{'
scope: "tool:edit, tool:write"
interruptMode: never
repeatMode: after-gap
---

Trace input to this operation. Replace unsafe execution or interpolation with argument arrays, safe parsing, escaped text or parameterized queries. Verify trust boundaries with `rule://security-review`.
