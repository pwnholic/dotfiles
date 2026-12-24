---
description: Gate on container runs that grant full host access (--privileged) or bind-mount sensitive host paths (/, ~, $HOME, /etc, /root, docker.sock).
condition:
  - '\b(?:docker|podman)\s+(?:run|create)\b[^\n;&|]*--privileged\b'
  - '\b(?:docker|podman)\s+(?:run|create|compose)\b[^\n;&|]*(?:\s-[a-zA-Z]*v[a-zA-Z]*\s+|--volume[= ])(?:\\?["''])?(?:/var/run/docker\.sock|/var/lib/docker|/etc|/root|~|\$\{HOME\}|\$HOME|/)(?=[:"''\s/]|$)'
  - '--mount\b[^\n;&|]*\b(?:source|src)=(?:\\?["''])?(?:/var/run/docker\.sock|/var/lib/docker|/etc|/root|~|\$\{HOME\}|\$HOME|/)(?=[,"''\s/]|$)'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

Privileged containers and sensitive host mounts can expose the host, including through the Docker socket. Require explicit approval for the exact privilege or mount. Prefer named volumes or the smallest sufficient read-only mount. Explain the exposure before asking.
