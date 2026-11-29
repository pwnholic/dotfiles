# mkcd — create a directory (and its parents), then enter it.
# Usage: mkcd project/new
#
# Errors handled:
#   - no argument                   → usage, return 1 (mkdir -p "" is cryptic)
#   - exists but is not a directory → message, return 1

function mkcd --description 'mkdir -p and cd'
    if test (count $argv) -eq 0
        echo "mkcd: usage: mkcd <directory>" >&2
        return 1
    end
    if test -e $argv[1]; and not test -d $argv[1]
        echo "mkcd: '$argv[1]' exists but is not a directory" >&2
        return 1
    end
    mkdir -p $argv[1]; and cd $argv[1]
end
