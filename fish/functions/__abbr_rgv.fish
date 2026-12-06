# __abbr_rgv — expansion for the `rgv` abbreviation: feed the current
# command line (the pattern you typed) to `rg --vimgrep` and open the
# results in nvim's quickfix via a temp file: `nvim -q <file>`.
#
# Uses a temp file rather than psub so the file survives until nvim has
# read it (psub's fifo can be reaped before nvim starts).
#
# Errors handled:
#   - rg not installed          → prints a hint instead of an empty command
#   - no matches                → still opens quickfix (empty), nvim handles it
#   - mktemp fails              → hint printed

function __abbr_rgv --description 'rg into nvim quickfix'
    not type -q rg; and begin
        echo 'echo "rgv: rg is not installed"'
        return
    end
    set -l q (mktemp 2>/dev/null)
    test -n "$q"; or begin
        echo 'echo "rgv: mktemp failed"'
        return
    end
    rg --vimgrep --smart-case -- (commandline -ct) >$q 2>/dev/null
    echo "nvim -q $q; and rm -f $q"
end
