# ~/.config/fish/config.fish -- entry point.
#
# fish sources conf.d/*.fish in alphabetical order, then this file. All
# configuration therefore lives in conf.d; this file only documents the
# order and disables the greeting for non-interactive shells.
#
#   conf.d/00-environment.fish  every mode: environment.d import + PATH
#   conf.d/10-shell.fish        interactive: look, vi mode, GPG, secrets, uv
#   conf.d/20-tools.fish        interactive: prompt and tool integrations
#   conf.d/30-keys.fish         interactive: abbreviations and key bindings
#
# 20-tools loads fzf before atuin so atuin owns Ctrl-R. 30-keys loads after
# every tool so custom bindings win over tool bindings.

if not status is-interactive
    return
end

set -g fish_greeting
