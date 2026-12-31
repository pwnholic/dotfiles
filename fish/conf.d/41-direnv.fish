# Load and unload per-directory .envrc files.
if not status is-interactive
    return 0
end

command -q direnv; or return 0
command direnv hook fish | source
