# AGENTS.md

Scope: `~/.config/environment.d/` only.

## Purpose

- `systemd-environment-d-generator` reads `*.conf` here into the systemd user manager environment; every user service and login session inherits the result.
- This is one global namespace, not per-application configuration.

## File naming

- Pattern: `NN-tool.conf`, two-digit zero-padded prefix, lowercase ASCII tool name.
- Prefix width is fixed at two digits. Ordering is lexicographic, not numeric: `100-x.conf` sorts before `20-x.conf`.
- `00-xdg.conf` defines `XDG_*` and must sort first; any file using `${XDG_*}` needs a higher prefix.
- One tool per file. No catch-all `misc.conf`.
- Renaming or renaming a file means checking every reference outside this directory.

## File contents

- Only `KEY=VALUE` assignments. No `export`, no command substitution, no shell conditionals.
- Expand with `${VAR}` or `$VAR`; a variable used here must be defined in an earlier-sorting file or already in the manager environment.
- Never hardcode a path that an `XDG_*` variable already provides.
- No duplicate keys across files. On a collision the lexicographically latest filename wins, silently.
- Comments only when a value is non-obvious; one line per file at most.
- Never put secrets, tokens, or credentials here.

## Precedence

- Files are collected from `~/.config`, `/etc`, `/run`, `/usr/local/lib`, `/usr/lib`, then sorted by filename globally.
- Vendor files live in `/usr/lib/environment.d`; do not edit them. Override with a file here that sorts later.
- `/etc/environment` is parsed through `99-environment.conf` and sorts last; avoid keys that belong there.
- Before adding a key, check that no vendor file already sets it: `comm -12 <(cat ~/.config/environment.d/*.conf | cut -d= -f1 | sort -u) <(cat /usr/lib/environment.d/*.conf /etc/environment | grep -E '^[A-Za-z_][A-Za-z0-9_]*=' | cut -d= -f1 | sort -u)`.

## Verification

- After any edit, compare the normalized assignment set before and after: strip comments and blanks, sort, diff. Existing values must not change unless intended.
- Confirm no duplicate keys: `cat *.conf | cut -d= -f1 | sort | uniq -d` must be empty.
- Changes take effect only when the user manager restarts (logout/login). Do not report them as active before that.
- `systemd-analyze cat-config environment.d` does not support this directory; do not use it as proof.
