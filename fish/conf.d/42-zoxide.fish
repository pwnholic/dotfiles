# zoxide: `z` jumps to a directory by frecency.
if not status is-interactive
    return 0
end

command -q zoxide; or return 0
command zoxide init fish | source
