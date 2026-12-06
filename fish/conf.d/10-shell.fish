# 10-shell.fish -- interactive shell basics.
#
# Runs before 20-tools.fish on purpose: vi key bindings must exist before
# `fzf --fish` binds keys in insert mode (fzf does not install vi mode and
# would be wiped if vi mode came later). 30-keys.fish runs last.
#
# Portable variables (EDITOR, LESS, FZF_*, PATH, ...) live in
# 00-environment so non-interactive shells see them too. This file is
# interactive-only, one section per concern.

if not status is-interactive
    return
end

# --- Appearance ---------------------------------------------------------
# Ayu Dark palette, shared with the FZF_* colors in 00-environment.fish:
# change a hex value in both places if you re-theme.
set -g fish_escape_delay_ms 10
set -g fish_cursor_default block
set -g fish_cursor_insert line
set -g fish_cursor_replace_one underscore
set -g fish_cursor_visual block

set -g fish_color_autosuggestion 5a6673
set -g fish_color_command 59c2ff
set -g fish_color_keyword ff8f40
set -g fish_color_param bfbdb6
set -g fish_color_string aad94c
set -g fish_color_redirection f29668
set -g fish_color_error d95757
set -g fish_color_comment 5a6673
set -g fish_color_quote e6c08a
set -g fish_color_operator 39bae6
set -g fish_color_escape 95e6cb
set -g fish_color_search_match --background=475266

set -g fish_pager_color_prefix 59c2ff
set -g fish_pager_color_completion bfbdb6
set -g fish_pager_color_description 5a6673

# --- Vi mode --------------------------------------------------------------
# Turn off with: set -U fish_no_vi 1
if __fish_enabled vi
    fish_vi_key_bindings
end

# --- GPG ------------------------------------------------------------------
# pinentry needs this shell's tty. A failed `tty` prints "not a tty" and
# exits 1; `set` propagates the substitution status, so the value is never
# exported in that case.
set -l tty_name (tty 2>/dev/null)
if test $status -eq 0; and test -n "$tty_name"
    set -gx GPG_TTY $tty_name
else
    set -e GPG_TTY
end

# --- Secrets --------------------------------------------------------------
# `secrets` writes the session file with mode 600 in $XDG_RUNTIME_DIR
# (path defined in 00-environment.fish). Read it only when it is a
# regular file owned by us with private permissions.
if test -n "$__fish_secrets_env"; and test -f "$__fish_secrets_env"; and test -O "$__fish_secrets_env"
    if test (stat -c %a "$__fish_secrets_env" 2>/dev/null) = 600
        source "$__fish_secrets_env"
    end
end

# --- uv auto-venv ---------------------------------------------------------
# Entering a uv project activates .venv; leaving it deactivates. Creating
# a missing .venv runs `uv sync`. Logic: functions/__uv_auto_venv.fish.
# Opt out with: set -U fish_auto_venv 0
function __shell_on_pwd --on-variable PWD --description 'Run shell hooks after cd'
    __uv_auto_venv
end

__uv_auto_venv
