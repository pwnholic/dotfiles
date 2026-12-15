function __starship_tier --description 'Choose the starship profile for the current terminal width'
    set -q COLUMNS; or return 0
    if test "$COLUMNS" -ge 90
        echo full
    else if test "$COLUMNS" -ge 60
        echo compact
    else if test "$COLUMNS" -ge 44
        echo minimal
    else if test "$COLUMNS" -ge 33
        echo tiny
    else if test "$COLUMNS" -ge 20
        echo micro
    else
        echo nano
    end
end
