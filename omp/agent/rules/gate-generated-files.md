---
description: Gate on hand edits to lockfiles, vendored directories, minified bundles, and generated code.
condition:
  - '**/package-lock.json'
  - '**/yarn.lock'
  - '**/pnpm-lock.yaml'
  - '**/bun.lock'
  - '**/Cargo.lock'
  - '**/poetry.lock'
  - '**/uv.lock'
  - '**/Gemfile.lock'
  - '**/composer.lock'
  - '**/go.sum'
  - '**/node_modules/**'
  - '**/.next/**'
  - '**/dist/**'
  - '**/__pycache__/**'
  - '**/*.min.js'
  - '**/*.min.css'
  - '**/*.pb.go'
  - '**/*_pb2.py'
  - '**/*_pb2_grpc.py'
  - '**/*.generated.*'
  - '**/*.gen.go'
interruptMode: tool-only
repeatMode: after-gap
---

This file is generated or vendored. Do not hand-edit it. Change the source and regenerate with the project's own command (the package manager for lockfiles, the generator for `*.pb.go` and similar). If a manual edit is truly unavoidable, tell the user why first.
