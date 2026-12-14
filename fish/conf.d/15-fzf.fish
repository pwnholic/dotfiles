# fzf key bindings: Ctrl-T files, Alt-C directories.
# Load order: after 10-interactive.fish (fzf resets bindings),
# before 40-atuin.fish (atuin takes Ctrl-R last).
if not status is-interactive
    return 0
end

command -q fzf; or return 0

# environment.d can lag until re-login; keep the default preview available.
if set -q FZF_DEFAULT_OPTS
    set -gx FZF_DEFAULT_OPTS (string replace -- '--preview-window=right,55%,border-sharp' '--preview-window=right,55%,border-left' "$FZF_DEFAULT_OPTS")
    if not string match -q -- '*--preview *' "$FZF_DEFAULT_OPTS"
        set -gx FZF_DEFAULT_OPTS "$FZF_DEFAULT_OPTS --preview '/home/pwnholic/.local/bin/fzf-preview {}'"
    end
end

fzf --fish | source
