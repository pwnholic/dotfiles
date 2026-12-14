# Starship prompt.
if not status is-interactive
    return 0
end

command -q starship; or return 0
starship init fish | source
