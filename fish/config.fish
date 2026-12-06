# ~/.config/fish/config.fish -- entry point.
#
# fish sources conf.d/*.fish in alphabetical order, then this file. All
# configuration therefore lives in conf.d; this file only documents the
# layout and disables the greeting for interactive shells.
#
#   conf.d/00-environment.fish  every mode: environment.d import, PATH,
#                               editor/pager, per-app vars, fzf defaults,
#                               ssh-agent, secrets path
#   conf.d/10-shell.fish        interactive: appearance, vi mode, GPG,
#                               secrets loading, uv auto-venv
#   conf.d/20-tools.fish        interactive: prompt and tool integrations
#   conf.d/30-keys.fish         interactive: abbreviations + bindings
#
# Sections inside a file are the unit of modularity here; a new file is
# only warranted when a part needs a different load condition or order.
#
# Order invariants: 10 before 20 (fzf needs vi insert mode), inside 20
# fzf before atuin (atuin must own Ctrl-R), 30 last (custom bindings win).
#
# Customization: turn a module off with a universal variable, e.g.
#   set -U fish_no_atuin 1        # next shell: atuin off, fzf keeps Ctrl-R
#   set -U -e fish_no_atuin       # on again
# Modules: starship fzf atuin zoxide direnv fnm vi. The uv auto-venv uses
# its older opt-out: set -U fish_auto_venv 0. `fish-config status` shows
# what is currently disabled. Full guide: README.md in this directory.
#
# After editing: fish-config check, then fish-config reload (or a new shell).

if not status is-interactive
    return
end

set -g fish_greeting

# opencode's bin dir lives in conf.d/00-environment.fish (PATH section)
# so every shell sees it, not only interactive ones.

# Added by codebase-memory-mcp install
fish_add_path /home/pwnholic/.local/bin
