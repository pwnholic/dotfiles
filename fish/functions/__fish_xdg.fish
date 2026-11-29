# __fish_xdg — resolve an XDG base directory with a correct fallback.
#
# Usage:  set -l dir (__fish_xdg cache)         → $XDG_CACHE_HOME or ~/.cache
#         set -l dir (__fish_xdg data)          → $XDG_DATA_HOME  or ~/.local/share
#         set -l dir (__fish_xdg state)         → $XDG_STATE_HOME or ~/.local/state
#         set -l dir (__fish_xdg config)        → $XDG_CONFIG_HOME or ~/.config
#
# Why this exists: the pattern
#     set -l x $XDG_CACHE_HOME; test -n "$x"; or set -l x $HOME/.cache
# was duplicated in four places (02-universal, __tool_init, secrets,
# 03-shell-env). One definition now; every caller gets the same fallback.
#
# `{$XDG_CACHE_HOME:-$HOME/.cache}` is NOT valid fish (that is bash syntax
# and becomes brace expansion) — never inline it.
#
# NB: each branch does its own `echo` INSIDE the `case`. A `set -l` inside a
# case block is not visible after the `switch` (fish block scope) — a version
# of this that assigned inside and echoed outside returned "" for everything.
#
# Errors handled: unknown kind → return 1 (callers `test -n`).

function __fish_xdg --description 'Resolve an XDG base dir with fallback'
    switch $argv[1]
        case cache
            test -n "$XDG_CACHE_HOME"; and echo $XDG_CACHE_HOME; or echo $HOME/.cache
        case data
            test -n "$XDG_DATA_HOME"; and echo $XDG_DATA_HOME; or echo $HOME/.local/share
        case state
            test -n "$XDG_STATE_HOME"; and echo $XDG_STATE_HOME; or echo $HOME/.local/state
        case config
            test -n "$XDG_CONFIG_HOME"; and echo $XDG_CONFIG_HOME; or echo $HOME/.config
        case '*'
            return 1
    end
end
