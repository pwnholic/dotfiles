# y — copy stdin or a file's contents to the Wayland clipboard.
# Usage: y < file   |   echo x | y   |   y file.txt
#
# Errors handled:
#   - wl-copy missing                 → message + package, return 127
#   - argument not a readable file    → message, return 1 (never silent)
#   - more than one argument          → usage, return 1

function y --description 'yank file/stdin to clipboard'
    if not type -q wl-copy
        echo "y: 'wl-copy' is not installed (pacman -S wl-clipboard)" >&2
        return 127
    end
    switch (count $argv)
        case 0
            wl-copy
        case 1
            if not test -r $argv[1]
                echo "y: cannot read '$argv[1]'" >&2
                return 1
            end
            wl-copy <$argv[1]
        case '*'
            echo "y: usage: 'y < file', 'cmd | y', or 'y file' (one file)" >&2
            return 1
    end
end
