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

This gives the container the host. `--privileged` enables all Linux kernel capabilities and disables the default seccomp profile, giving the container full access to the host. A bind mount of `/`, a home directory, `/etc`, `/root`, or the Docker socket lets container processes read and write host files; the socket means full daemon control, i.e., root on the host. Prefer named volumes or one narrow project directory; when a host path must be mounted, mount the smallest directory that works and add `:ro` unless the container must write. Run this only when the user asked for this exact flag or mount; otherwise stop and ask, stating what the container would be able to touch.
