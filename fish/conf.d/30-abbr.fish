# Command-position abbreviations. Arguments are never expanded.
if not status is-interactive
    return 0
end

abbr --add --global --position command g git
abbr --add --global --position command cl clear
abbr --add --global --position command ll 'ls -lh'
abbr --add --global --position command la 'ls -lAh'
