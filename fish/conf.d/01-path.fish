# 01-path.fish — PATH. Runs in EVERY mode (interactive, fish -c, scripts).
# Requires 00-environment.fish (CARGO_HOME, BUN_INSTALL, GOBIN…) first.
#
# PATH is deliberately NOT set in environment.d: a `PATH=` line there
# REPLACES the whole PATH (drops /usr/bin). fish_add_path is idempotent and
# we call it on every shell on purpose — kitty spawns fish without -l, so a
# login-only guard would leave every terminal without these entries.
#
# TO ADD A DIRECTORY: one line in __add_path_if_exists below. It is skipped
# until the directory exists, so entries for not-yet-installed tools are safe.
#
# Performance: `fish_add_path` is a fish function (no process) but still
# does bookkeeping per call; entries are passed as ONE list so it runs once.
#
# Errors handled:
#   - variable empty or unset           → falls back to the default location
#   - directory does not exist          → skipped (fish_add_path "" adds "/")
#   - parent PATH lacks /usr/bin        → restored

function __add_path_if_exists --description 'fish_add_path only for existing dirs'
    set -l dirs
    for dir in $argv
        test -n "$dir"; and test -d $dir; and set -a dirs $dir
    end
    test (count $dirs) -gt 0; and fish_add_path -m $dirs
end

# Toolchain bin dirs. Each line: $VAR if set, else its default location
# (mirrors ~/.config/environment.d so PATH is right even without that file).
set -l cargo_bin $CARGO_HOME/bin
test -n "$CARGO_HOME"; or set -l cargo_bin $HOME/.local/share/cargo/bin
set -l bun_bin $BUN_INSTALL/bin
test -n "$BUN_INSTALL"; or set -l bun_bin $HOME/.local/share/bun/bin
set -l go_bin $GOBIN
test -n "$GOBIN"; or set -l go_bin $HOME/.local/share/go/bin
set -l deno_bin $DENO_INSTALL_ROOT/bin
test -n "$DENO_INSTALL_ROOT"; or set -l deno_bin $HOME/.local/share/deno/bin

__add_path_if_exists \
    $HOME/.local/bin \
    $cargo_bin \
    $bun_bin \
    $go_bin \
    $deno_bin \
    $HOME/.local/share/solana/install/active_release/bin \
    $HOME/go/bin \
    $HOME/.elan/bin \
    $HOME/.config/.foundry/bin
functions --erase __add_path_if_exists

# Sanity: /usr/bin must always be present (broken parent env, systemd units).
not contains -- /usr/bin $PATH; and set -gx PATH /usr/bin $PATH
