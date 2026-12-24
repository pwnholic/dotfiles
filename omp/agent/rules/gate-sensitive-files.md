---
description: Gate on creating or editing env files, private keys, keystores, and credential stores.
condition:
  - '**/.env'
  - '**/.env.local'
  - '**/.env.*.local'
  - '**/.env.production'
  - '**/.env.staging'
  - '**/.env.development'
  - '**/.env.test'
  - '**/*.key'
  - '**/*.p12'
  - '**/*.pfx'
  - '**/*.jks'
  - '**/*.keystore'
  - '**/id_rsa'
  - '**/id_ed25519'
  - '**/id_ecdsa'
  - '**/.netrc'
  - '**/.pypirc'
  - '**/.git-credentials'
  - '**/.aws/credentials'
  - '**/credentials.json'
  - '**/service-account*.json'
  - '**/*.tfstate'
  - '**/*.tfstate.backup'
interruptMode: tool-only
repeatMode: always
---

Only change this sensitive path when explicitly requested. Use placeholders, keep real credentials out of source and verify appropriate ignore rules.
