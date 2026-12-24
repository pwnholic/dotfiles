---
description: Gate on printing, copying, or uploading env files and credential stores through shell commands or the read tool.
condition:
  - '\b(?:cat|bat|less|more|head|tail|tac|nl|strings|xxd|od|base64|grep|egrep|rg|ag|sed|awk|cut|cp|scp|rsync|tar|zip|curl)\b[^\n;&|]*(?<![\w.-])\.env(?:\.(?!example\b|sample\b|template\b|dist\b)[\w.-]+)?(?![\w.-])'
  - '\b(?:cat|bat|less|more|head|tail|tac|nl|strings|xxd|od|base64|grep|egrep|rg|ag|sed|awk|cut|cp|scp|rsync|tar|zip|curl)\b[^\n;&|]*(?:\.aws/credentials|\.ssh/id_\w+\b(?!\.pub)|(?<![\w.-])id_(?:rsa|ed25519|ecdsa|dsa)\b(?!\.pub)|\.netrc\b|\.git-credentials\b|\.pypirc\b|\.docker/config\.json|\.kube/config)'
  - '"paths?"\s*:\s*\[?\s*"[^"]*(?<![\w.-])\.env(?:\.(?!example\b|sample\b|template\b|dist\b)[\w.-]+)?(?=["#:])'
scope: "tool:bash, tool:read"
interruptMode: tool-only
repeatMode: always
---

Avoid revealing credentials in tool results and provider logs. Use example files or loader code to identify variable names. Only inspect a specifically requested secret file to the minimum extent necessary. Never echo values.
