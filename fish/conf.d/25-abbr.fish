# Command-position abbreviations. Arguments are never expanded.
if not status is-interactive
    return 0
end

__command_abbr g git
__command_abbr cl clear
__command_abbr ll 'ls -lh'
__command_abbr la 'ls -lAh'
