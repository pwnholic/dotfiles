function __command_abbr --description 'Add a command-position abbreviation' --argument-names trigger
    if test (count $argv) -lt 2
        echo 'usage: __command_abbr TRIGGER EXPANSION...' >&2
        return 2
    end
    # --global keeps abbreviations session-local; fish_variables stays clean.
    abbr --add --global --position command $trigger $argv[2..-1]
end
