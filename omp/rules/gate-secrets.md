---
description: Gate on live-looking credentials in replies, edits, commands, or memory writes.
condition:
  - 'AKIA[0-9A-Z]{16}'
  - '-----BEGIN (?:[A-Z]+ )*PRIVATE KEY(?: BLOCK)?-----'
  - '\bgh[pousr]_[A-Za-z0-9]{36,}'
  - '\bgithub_pat_[A-Za-z0-9_]{50,}'
  - '\bglpat-[A-Za-z0-9_-]{20,}'
  - '\bxox[abposr]-[A-Za-z0-9-]{10,}'
  - '\bsk-(?:ant-|proj-|or-v1-)?[A-Za-z0-9_-]{32,}'
  - '\bAIza[0-9A-Za-z_-]{35}'
  - '\b[sr]k_live_[0-9a-zA-Z]{24,}'
  - '\bwhsec_[A-Za-z0-9]{24,}'
  - '\bnpm_[A-Za-z0-9]{36}\b'
  - '\bpypi-AgEIcHlwaS5vcmc[A-Za-z0-9_-]{50,}'
  - '\bhf_[A-Za-z0-9]{34,}\b'
  - '\bSG\.[A-Za-z0-9_-]{22}\.[A-Za-z0-9_-]{43}\b'
  - '\bya29\.[A-Za-z0-9_-]{50,}'
  - '\bdop_v1_[a-f0-9]{64}\b'
  - '\beyJ[A-Za-z0-9_-]{10,}\.eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'
  - '\b(?:postgres(?:ql)?|mysql|mongodb(?:\+srv)?|redis|amqp)://[^\s:@/]+:[^\s:@/]{3,}@(?!localhost\b|127\.0\.0\.1\b|\[::1\])[^\s/]+'
  - '(?i)\bbearer\s+[A-Za-z0-9._~+/=-]{24,}(?=["''\s,;)]|$)'
  - '(?i)\bbasic\s+[A-Za-z0-9+/]{16,}={0,2}(?=["''\s,;)]|$)'
scope: "text, tool"
interruptMode: always
repeatMode: always
---

The output contains what looks like a live credential. Do not put it in files, commands, memory, logs, or replies. Reference it through an environment variable or the project's secret store, and redact it in prose (for example `sk-...abcd`). If it is a test fixture, make it obviously fake. If a real secret is already committed or shared, tell the user it must be rotated.
