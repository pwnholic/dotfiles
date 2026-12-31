# List the new directory after an interactive directory change.
if not status is-interactive
    return 0
end

function __autols_on_pwd --on-variable PWD
    __autols
end
