function __starship_fits --description 'Check whether rendered prompt text fits the terminal' --argument-names text
    set -q COLUMNS; or return 0
    for line in (string split \n -- $text)
        # --visible ignores the ANSI sequences, so this is the drawn width.
        test (string length --visible -- $line) -le "$COLUMNS"; or return 1
    end
end
