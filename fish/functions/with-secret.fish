function with-secret --description 'Run CMD with VAR set from a gopass entry: with-secret VAR ENTRY CMD [ARG...]'
    if test (count $argv) -lt 3
        echo 'usage: with-secret VAR ENTRY CMD [ARG...]' >&2
        return 2
    end

    set -l var $argv[1]
    set -l entry $argv[2]
    set -l cmd $argv[3..]

    string match -qr '^[A-Za-z_][A-Za-z0-9_]*$' -- $var
    or begin
        echo "with-secret: invalid variable name '$var'" >&2
        return 2
    end

    command -q gopass
    or begin
        echo 'with-secret: gopass is not installed' >&2
        return 1
    end

    # string collect keeps multi-line secrets as one value; pipestatus keeps
    # gopass's exit code through the pipe.
    set -l secret (command gopass show -o -- $entry | string collect)
    set -l st $pipestatus[1]
    if test $st -ne 0
        return $st
    end
    if test -z "$secret"
        echo "with-secret: gopass entry '$entry' is empty" >&2
        return 1
    end

    # Function-local and exported: child processes inherit it, the shell drops it on return.
    # It travels through the environment, never through argv, so `ps` cannot show it.
    set -lx $var "$secret"
    $cmd
    return $status
end
