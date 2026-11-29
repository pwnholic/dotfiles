# 10-appearance.fish — syntax colors (Ayu Dark), vi cursor shapes, escape
# delay. Interactive only.
#
# Errors handled: none needed — every statement is a plain `set -g` on a
# documented fish variable; no external command, nothing can fail.

if not status is-interactive
    return
end

# ---- Vi cursor shapes (native in fish 4.x) -----------------------------
set -g fish_cursor_default block
set -g fish_cursor_insert line
set -g fish_cursor_replace_one underscore
set -g fish_cursor_visual block

# ---- Instant escape: no key-sequence timeout in vi mode ----------------
set -g fish_escape_delay_ms 10

# ---- Syntax colors: Ayu Dark -------------------------------------------
set -g fish_color_autosuggestion 5a6673
set -g fish_color_command 59c2ff
set -g fish_color_keyword ff8f40
set -g fish_color_param bfbdb6
set -g fish_color_string aad94c
set -g fish_color_redirection f29668
set -g fish_color_error d95757
set -g fish_color_comment 5a6673
set -g fish_color_quote e6c08a
set -g fish_color_operator 39bae6
set -g fish_color_escape 95e6cb
set -g fish_color_search_match --background=475266

# ---- Pager colors ------------------------------------------------------
set -g fish_pager_color_prefix 59c2ff
set -g fish_pager_color_completion bfbdb6
set -g fish_pager_color_description 5a6673
