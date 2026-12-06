# Fish configuration

Modular fish config in four `conf.d` files, loaded in alphabetical order
before `config.fish`. Sections inside a file are the unit of modularity;
a new file is only warranted when a part needs a different load
condition or load order. The reusable parts live in `functions/`:
`__tool_init` (cached tool init), `__fish_xdg` (XDG fallbacks),
`__fish_enabled` (module toggles), `secrets`, `sol`, and friends.
Functions are lazy-autoloaded by fish and cost nothing at startup;
completions in `completions/` load only when needed.

## Layout

- `00-environment.fish` -- every shell (also `fish -c` and scripts):
  imports `~/.config/environment.d` (source of truth for tool
  locations), then PATH, editor/pager variables, per-app variables,
  `FZF_*` defaults, ssh-agent fallback, and the secrets session path.
- `10-shell.fish` -- interactive only: appearance (Ayu Dark), vi mode,
  GPG_TTY, secrets loading, uv auto-venv hook. Runs before tools because
  fzf needs vi insert mode to exist.
- `20-tools.fish` -- interactive only: one guarded section per tool
  (starship, fzf, atuin, zoxide, direnv, fnm). Order is load-bearing:
  fzf before atuin, because atuin must own Ctrl-R.
- `30-keys.fish` -- interactive only: abbreviations (editor, files, git,
  system, dev sections) and custom key bindings. Last, so bindings win
  over tool bindings.

`config.fish` only documents this layout and disables the greeting.
Fisher-managed plugins are recorded in `fish_plugins`; fisher itself is
`functions/fisher.fish`.

## Customization

Turn a module off with a universal variable; it applies from the next
shell on. `fish-config status` shows what is currently disabled:

```fish
set -U fish_no_atuin 1     # atuin off; fzf keeps Ctrl-R
set -U fish_no_starship 1  # fall back to fish's default prompt
set -U fish_no_vi 1        # emacs-style bindings instead of vi
set -U -e fish_no_atuin    # re-enable
```

Available toggles: `starship`, `fzf`, `atuin`, `zoxide`, `direnv`, `fnm`,
`vi` (all named `fish_no_<module>`, checked via `__fish_enabled` in
`functions/`). The uv auto-venv keeps its older opt-out:
`set -U fish_auto_venv 0`.

## Adding things

- New tool integration: add a guarded section to `20-tools.fish`
  following the existing pattern (`if __fish_enabled <name>` +
  `__tool_init <name> <binary> <init args>`). `__tool_init` caches the
  init output so startup stays fast. Only split it into its own file if
  it needs a different load condition or order.
- New abbreviation: add one `__cmd_abbr` line in the matching section of
  `30-keys.fish`.
- New PATH entry: add the bin dir to the list in the PATH section of
  `00-environment.fish`. Tool locations themselves belong in
  `~/.config/environment.d`.
- Fisher plugin: `fisher install owner/repo`. It lands in `functions/`,
  `conf.d/`, and `completions/`, and is recorded in `fish_plugins`.
  `fisher list`, `fisher update`, and `fisher remove` manage it. Note
  fisher-installed plugins can bring their own `conf.d` bindings: avoid
  plugins that duplicate a tool already integrated here (for example a
  second fzf widget or prompt).

## Checking and reloading

```fish
fish-config check    # parse every file; one syntax error cancels the whole config
fish-config status   # what is loaded in this shell, and what is disabled
fish-config reload   # re-source conf.d in the current shell
```

Run `fish-config check` after every edit, before reloading.

## Secrets

API keys are not stored here. `secrets` (in `functions/`) loads them from
`pass` into a mode-600 session file in `$XDG_RUNTIME_DIR`; new shells read
that file (secrets section in `10-shell.fish`). Registry: `secrets.list`.
Keys are never written to history (see `fish_should_add_to_history`).
