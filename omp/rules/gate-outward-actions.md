---
description: Gate on commits, pushes, PR and issue writes, releases, publishes, deploys, and messages to external services.
condition:
  - '\bgit\s+(?:-C\s+\S+\s+)?(?:commit|push)\b'
  - '\bgh\s+(?:pr\s+(?:create|merge|comment|review|edit|close|ready)|issue\s+(?:create|comment|edit|close)|release\s+(?:create|upload|edit|delete)|repo\s+(?:create|delete|edit)|workflow\s+run|(?:secret|variable)\s+(?:set|delete|remove))\b'
  - '\bgh\s+api\b[^\n;&|]*(?:\s-X\s*|\s--method[\s=])["'']?(?:POST|PUT|PATCH|DELETE)\b'
  - '\b(?:npm|pnpm|yarn|bun)\s+publish\b'
  - '\b(?:cargo\s+publish|twine\s+upload|gem\s+push|poetry\s+publish|uv\s+publish|mvn\s+deploy|docker\s+push|podman\s+push)\b'
  - '\b(?:kubectl\s+(?:apply|delete|rollout|scale|patch|create)|terraform\s+(?:apply|destroy)|tofu\s+(?:apply|destroy)|pulumi\s+(?:up|destroy)|helm\s+(?:install|upgrade|uninstall|rollback)|(?:fly|flyctl|firebase|serverless|sls|wrangler)\s+deploy)\b'
  - '\b(?:vercel|netlify)\b[^\n;&|]*\s--prod\b'
  - '\b(?:hooks\.slack\.com/services|discord(?:app)?\.com/api/webhooks)\b'
  - '\bpr_(?:create|update|push)\b'
scope: "tool:bash, tool:github"
interruptMode: tool-only
repeatMode: always
---

This call commits, pushes, publishes, deploys, or writes to a PR, an issue, or an external service. Run it only if the user explicitly authorized this exact action in this session, or if the call merely mentions the action (for example a search for the text). Otherwise do not run it: finish the local work, summarize what would be committed, pushed, or published, and ask.
