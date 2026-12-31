# atuin: Ctrl-R and Up open its search UI.
# Loaded after 40-fzf.fish so atuin owns Ctrl-R.
set -gx ATUIN_HOME "$HOME/.config/atuin"

if not status is-interactive
    return 0
end

command -q atuin; or return 0
command atuin init fish | source
