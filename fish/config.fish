# ~/.config/fish/config.fish — fish entry point.
#
# EXECUTION ORDER (verified on fish 4.9): fish sources conf.d/*.fish in
# ALPHABETICAL order, THEN this file. So this file must NOT source conf.d
# itself (a manual loop would run every file twice).
#
# Layout (one file = one responsibility, numbered = explicit order):
#
#   conf.d/00-environment.fish   ~/.config/environment.d import (every mode)
#   conf.d/01-path.fish          PATH (every mode; needs 00)
#   conf.d/02-universal.fish     set -Ux shell-only vars, once per edit
#   conf.d/03-shell-env.fish     GPG_TTY + secrets (per shell)
#   conf.d/04-dev.fish           uv auto-venv hook
#   conf.d/10-appearance.fish    colors, cursor, greeting
#   conf.d/20-vi-mode.fish       vi key bindings (must precede fzf --fish)
#   conf.d/21-starship.fish      prompt
#   conf.d/23-fzf.fish           file/dir picker (binds Ctrl-R; atuin wins)
#   conf.d/24-atuin.fish         history search — AFTER fzf so Ctrl-R is atuin
#   conf.d/30-abbr.fish          abbreviations (command position; fish ≥ 4.9 default)
#   conf.d/31-bindings.fish      custom key bindings
#
#   functions/*.fish             autoloaded on use (zero startup cost):
#                                fish_title, fish_should_add_to_history
#                                (event hooks — must live here, not conf.d),
#                                __tool_init, __fish_xdg, secrets, venv,
#                                __uv_auto_venv, fish-config, y, nv, mkcd, tsc
#
# Design rules:
#   - Fish builtins and tool defaults first; no hand-written replacements for
#     something fish or a tool already provides (starship add_newline instead
#     of a CPR-based "newline after output", which needed a non-builtin
#     cursorpos and touched the tty after every command).
#   - Guards use `return`, never `exit`: `return` only leaves the file.
#   - Nothing depends on `status is-login`: kitty spawns fish WITHOUT -l.
#   - Variables shared with functions are `set -g`, never file-level `set -l`.
#   - `{$VAR:-default}` and `${VAR:+x}` are BASH syntax; fish treats the
#     first as brace expansion and the second as a literal.
#   - No `source` of external output without validation (see __tool_init).
#   - Event functions (fish_title, fish_should_add_to_history, …) are
#     pre-existing builtins: define them in functions/, never via
#     `functions -c` (it refuses to overwrite → noisy stderr every shell).
#   - Tool load order decides who owns a key: the LAST init wins. atuin is
#     loaded after fzf on purpose so Ctrl-R is atuin, not fzf's history.
#   - After editing ANY config file run `fish-config check`: one syntax
#     error cancels the WHOLE conf.d (verified), so it must never ship.

if not status is-interactive
    # Non-interactive (fish -c, scripts): env from 00/01 is all it needs.
    return
end

# No greeting; starship draws the prompt (its own add_newline = true).
set -g fish_greeting

# Added by codebase-memory-mcp install
fish_add_path /home/pwnholic/.local/bin
