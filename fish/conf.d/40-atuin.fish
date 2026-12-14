# atuin: Ctrl-R and Up open its search UI.
# Loaded after 15-fzf.fish so atuin owns Ctrl-R.
if not status is-interactive
    return 0
end

command -q atuin; or return 0
atuin init fish | source
