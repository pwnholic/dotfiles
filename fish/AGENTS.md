# AGENTS.md

Scope: `~/.config/fish/` plus the theme/tool companions it names.

## Purpose

- Fish startup and interactive helpers. Static environment variables are owned by
  `~/.config/environment.d/`; fish exports only the per-terminal `GPG_TTY`.
- `conf.d/` runs in lexicographic order for every shell; `config.fish` is
  intentionally absent.

## Layout

- `conf.d/NN-tool.fish`: one concern per file, two-digit prefix.
- `functions/name.fish`: one autoloaded function per file; the filename equals
  the function name; private helpers start with `__`.
- `completions/command.fish`: one command per file.
- `tests/*.test.fish`: isolated tests run by `make test`.
- `fish_variables`: generated machine state; never hand-edit.

## Environment

- Never set static environment variables here. Put them in
  `environment.d/NN-tool.conf` and check for duplicate keys:
  `cat ~/.config/environment.d/*.conf | grep -v '^#' | cut -d= -f1 | sort | uniq -d`
- Fish-owned export: `GPG_TTY` in `10-interactive.fish`; environment.d has no tty.
- PATH and tool homes (cargo, avm, solana, ssh-agent) come from environment.d.
  `01-cargo.fish` was removed; `$CARGO_HOME/bin` is already in the PATH from
  `15-solana.conf`.
- Theme companions: `~/.config/starship.toml`, `environment.d/16-fzf.conf`,
  `environment.d/17-ripgrep.conf`, `~/.config/ripgrep/config`, plus the existing
  `~/.config/bat/config` and `~/.config/eza/theme.yml`.

## Startup order

- `05-theme.fish` applies Noctalia Ayu Dark fish colors before UI init.
- `10-interactive.fish` sets vi bindings, restores alt-backspace, disables the
  greeting, and supplies `GPG_TTY`. It must run before `15-fzf.fish`; fzf rebinds
  keys.
- `15-fzf.fish` must run before `40-atuin.fish`; atuin owns Ctrl-R.
- `25-abbr.fish` adds command-position abbreviations.
- Every other `conf.d` snippet starts with `status is-interactive; or return 0`.

## Writing snippets

- Guard external tools with `command -q tool`; guard sourced files with `test -f`.
- Let failures print; do not blanket-suppress stderr.
- Use `return 0` to stop a sourced file; do not use `exit`.
- No aliases. Use `__command_abbr` (`abbr --global --position command`) so
  abbreviations stay session-local and arguments are never expanded.

## Theme

- Source of truth: `~/.config/noctalia/palettes/ayu.json` (Ayu Dark).
- `05-theme.fish` sets `fish_color_*` globally; `starship.toml` mirrors the same
  palette; fzf and ripgrep colors live in their environment.d/config files.
- Keep them in sync when the palette changes.
- Do not source `~/.config/fzf/themes/noctalia.fish`; it writes universal
  environment variables.

## Generated completions

Never edit these by hand; `Makefile` excludes them from `fish_indent` via
`GENERATED`:

| File | Regenerate with |
|---|---|
| `completions/gh.fish` | `gh completion -s fish` |
| `completions/omp.fish` | `omp completions fish` |
| `completions/avm.fish` | `avm completions fish` |
| `completions/surfpool.fish` | `surfpool completions fish` (writes into the cwd) |
| `completions/solana.fish` | `solana completion --shell fish` |
| `completions/fd.fish` | `fd --gen-completions fish` |
| `completions/rg.fish` | `rg --generate complete-fish` |
| `completions/bat.fish` | `bat --completion fish` |

Hand-written: `completions/gitui.fish`, `completions/with-secret.fish`,
`completions/ssh.fish`, `completions/scp.fish`.

## Adding a tool

1. Env vars: `~/.config/environment.d/NN-tool.conf`; no duplicate keys.
2. Startup: `conf.d/NN-tool.fish` with an interactive guard and `command -q`.
3. Helpers: `functions/name.fish`; the filename must match the function.
4. Completions: `completions/command.fish`; if generated, add a header and list
   it in `GENERATED`.
5. Run `make check`.

## Solana toolchain

- Helpers live in `functions/`: `solana-doctor.fish`, `solana-update.fish`,
  `anchor-use.fish`.
- `solana-doctor` is read-only. Do not call `anchor --version`: AVM installs and
  switches Anchor, plus the matching Solana CLI, as a side effect. Read
  `$AVM_HOME/.version` instead.
- AVM can rewrite `~/.config/solana/install/config.yml` without `json_rpc_url`
  and `update_manifest_pubkey`, breaking `agave-install`. If
  `agave-install info --local` fails, restore those fields.

## Verification

- `make check`: `lint` = `fish --no-execute` for every `.fish` plus
  `fish_indent --check` for non-generated files; `test` = every
  `tests/*.test.fish`.
- Non-interactive startup must stay clean: `fish -c 'echo ok'`.
- To smoke-test interactive startup without the SSH passphrase prompt:
  `env -u SSH_AUTH_SOCK fish -i -c '<command>'`.
- `environment.d` changes take effect only after the systemd user manager
  restarts (logout/login); do not claim them active earlier.
