---
description: Gate on overriding default cache, dependency, or module paths, or redirecting installs to /tmp.
condition:
  - '(?:^|[\s;&|"(])(?:export\s+)?(?:PYTHONPATH|PYTHONUSERBASE|GOPATH|GOCACHE|GOMODCACHE|PIP_TARGET|PIP_PREFIX|PIP_CACHE_DIR|UV_CACHE_DIR|CARGO_HOME|RUSTUP_HOME|npm_config_cache|npm_config_prefix|NPM_CONFIG_CACHE|NPM_CONFIG_PREFIX|YARN_CACHE_FOLDER|BUN_INSTALL|BUN_INSTALL_CACHE_DIR|XDG_CACHE_HOME|GRADLE_USER_HOME|HOME)='
  - '--(?:prefix|target|root|cache-dir|cache|install-dir|user-data-dir)[= ]+/tmp\b'
scope: tool:bash
interruptMode: tool-only
repeatMode: always
---

Keep standard cache, dependency and module paths. If access fails, report the required permission and ask. Never use an environment override or temporary install path to escape restrictions.
