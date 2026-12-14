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

This reads or copies a secrets file, which puts live values into the conversation and the provider logs. Do not print it. To learn which variables exist, read `.env.example` or the code that loads them, and refer to values by name. If the user asked for exactly this file, read only what is needed and never repeat the values in your reply.
