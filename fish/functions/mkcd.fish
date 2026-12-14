function mkcd --description 'Create a directory (with parents) and enter it'
    if test (count $argv) -ne 1
        echo 'usage: mkcd DIR' >&2
        return 2
    end

    command mkdir -p -- $argv[1]
    or return $status

    cd -- $argv[1]
end
