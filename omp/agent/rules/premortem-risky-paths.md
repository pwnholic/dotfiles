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

Confirm an existing pre-mortem covers this change. Otherwise follow `rule://pre-mortem` before editing. For persistent data or schema changes also apply `rule://schema-migration`.
