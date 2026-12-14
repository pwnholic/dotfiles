---
description: First edit to a high-risk file in a session (migrations, SQL, schemas, infrastructure, CI, containers, auth, payments); run the pre-mortem first.
condition:
  - '**/migrations/**'
  - '**/alembic/versions/**'
  - '**/*.sql'
  - '**/schema.prisma'
  - '**/*.proto'
  - '**/openapi*.yaml'
  - '**/openapi*.yml'
  - '**/openapi*.json'
  - '**/*.tf'
  - '**/*.tfvars'
  - '.github/workflows/**'
  - '**/.gitlab-ci.yml'
  - '**/Jenkinsfile'
  - '**/.circleci/**'
  - '**/.husky/**'
  - '**/Dockerfile'
  - '**/Dockerfile.*'
  - '**/docker-compose*.yml'
  - '**/k8s/**'
  - '**/helm/**'
  - '**/Chart.yaml'
  - '**/auth/**'
  - '**/payments/**'
  - '**/billing/**'
interruptMode: tool-only
repeatMode: once
---

You are about to change a high-risk file. If you have not run a pre-mortem covering this change, read `rule://pre-mortem` and run it now (for schema or stored-data changes also `rule://schema-migration`), then continue. If one already covers it, continue.
