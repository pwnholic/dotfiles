# Fallback for sessions started without a usable TERM (e.g. TERM unset or
# "dumb"): starship refuses to draw and tools lose color. A real terminal
# already exports its own value (kitty: xterm-kitty), so never overwrite one.

if not status is-interactive
    return 0
end

if not set -q TERM; or test "$TERM" = dumb
    set -gx TERM xterm-256color
end
