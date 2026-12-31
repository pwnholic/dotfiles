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

Find the source and regenerate this artifact with its owning tool. Avoid manual changes to generated or vendored files. Explain any unavoidable exception before editing.
