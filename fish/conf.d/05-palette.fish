# Noctalia Ayu Dark palette tokens. Source of truth: ~/.config/noctalia/palettes/ayu.json.
# Interactive only: tokens are consumed by the theme, fzf, and prompt snippets.
if not status is-interactive
    return 0
end

set -g __palette_bg '#0d1017'
set -g __palette_surface '#141821'
set -g __palette_hover '#1c212b'
set -g __palette_selection_bg '#172e51'
set -g __palette_fg '#bfbdb6'
set -g __palette_muted '#5a6378'
set -g __palette_comment '#5a6673'

set -g __palette_accent '#e6b450'
set -g __palette_accent_text '#0d1017'
set -g __palette_green '#aad94c'
set -g __palette_green_alt '#70bf56'
set -g __palette_red '#d95757'
set -g __palette_red_bright '#f07178'
set -g __palette_red_alt '#f06b73'
set -g __palette_blue '#4fbfff'
set -g __palette_blue_bright '#59c2ff'
set -g __palette_cyan '#95e6cb'
set -g __palette_yellow '#fdb04c'
set -g __palette_orange '#ff8f40'
set -g __palette_salmon '#f29668'
set -g __palette_magenta '#d0a1ff'
