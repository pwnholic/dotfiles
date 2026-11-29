# 31-bindings.fish — custom keys on top of vi mode. Interactive only.
#
# Runs after 20-vi-mode and 21-23 tools so it only ADDS bindings and never
# fights with fzf/atuin for the same key.
#
# Errors handled:
#   - fzf not installed                     → Ctrl-O binding skipped
#   - atuin init failed (no _atuin_search)  → `/` left as fish's default
#     search; never bound to a missing function (the key would go dead)

if not status is-interactive
    return
end

# ---- Insert mode --------------------------------------------------------
# Ctrl-F / → : accept autosuggestion.
bind -M insert ctrl-f accept-autosuggestion
bind -M insert right forward-char
# Ctrl-Z: resume suspended job (nvim flow).
bind -M insert ctrl-z 'fg 2>/dev/null; commandline -f repaint'
# Ctrl-L: clear + repaint (both modes).
bind -M insert ctrl-l 'clear; commandline -f repaint'
bind -M default ctrl-l 'clear; commandline -f repaint'
# Alt-. : last argument (bash-ism).
bind -M insert alt-. history-token-search-backward

# ---- fzf: Ctrl-O file picker into the command line (besides Ctrl-T) ----
if type -q fzf
    bind -M insert ctrl-o 'commandline -i (fzf | string escape); commandline -f repaint'
end

# ---- atuin: `/` in vi normal = history search --------------------------
if functions -q _atuin_search
    bind -M default / _atuin_search
end
