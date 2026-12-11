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

This file holds secrets or is never meant to be edited by hand. Continue only if the user asked for this exact change. Write placeholders, never real values copied from another file, and make sure the file is gitignored. Put new variable names in `.env.example` instead.
