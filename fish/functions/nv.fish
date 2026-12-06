# nv — nvim with `file:LINE` jumping straight to that line (like compiler /
# rg output). Every other argument passes through unchanged.
# Usage: nv src/main.rs:42   |   nv +10 file   |   nv .
#
# Errors handled:
#   - `file:12` but the file does not exist → passed as-is (nvim reports it)
#   - `host:port` (localhost:8080)          → NOT a file:line target (file
#     must exist), passed through

function nv --description 'nvim, supports file:line targets'
    set -l args
    for a in $argv
        if string match -qr '^[^:]+:[0-9]+$' -- $a
            set -l parts (string split ':' $a)
            if test -e $parts[1]
                set -a args +$parts[2] $parts[1]
            else
                set -a args $a
            end
        else
            set -a args $a
        end
    end
    nvim $args
end
