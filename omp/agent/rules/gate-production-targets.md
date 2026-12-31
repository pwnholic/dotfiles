---
description: Gate on infrastructure, cloud, and database commands aimed at a production target.
condition:
  - '\b(?:kubectl|helm|terraform|tofu|pulumi|aws|gcloud|az|heroku|fly|flyctl|ansible|ansible-playbook|psql|mysql|mongosh|redis-cli|ssh|scp|rsync|doctl|vercel|netlify|firebase|wrangler|serverless|sls|cdk|eb)\b[^\n;&|]*\b(?:prod|production|prd)\b'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

Confirm the user identified this production target and operation. Limit authorized inspection to the requested read. Require explicit approval for writes, restarts, deployment, migration or data changes. Reproduce failures locally or in staging.
