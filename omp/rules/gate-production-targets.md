---
description: Gate on infrastructure, cloud, and database commands aimed at a production target.
condition:
  - '\b(?:kubectl|helm|terraform|tofu|pulumi|aws|gcloud|az|heroku|fly|flyctl|ansible|ansible-playbook|psql|mysql|mongosh|redis-cli|ssh|scp|rsync|doctl|vercel|netlify|firebase|wrangler|serverless|sls|cdk|eb)\b[^\n;&|]*\b(?:prod|production|prd)\b'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

This command targets a production system. Run it only if the user named this production target and operation. Read-only inspection the user asked for is fine. Any write, deploy, restart, migration, or data change needs explicit approval first. Never touch production to test or debug; reproduce locally or against staging.
