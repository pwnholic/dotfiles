function with-secret --description 'Run a command with gopass-backed environment variables: with-secret NAME=ENTRY... -- CMD [ARG...]'
    set -l cmd_index (contains -i -- -- $argv)
    if not set -q cmd_index[1]; or test $cmd_index -lt 2; or test (count $argv) -le $cmd_index
        echo 'usage: with-secret NAME=ENTRY... -- CMD [ARG...]' >&2
        return 2
    end

    set -l bindings $argv[1..(math $cmd_index - 1)]
    set -l cmd $argv[(math $cmd_index + 1)..-1]

    set -l names
    set -l entries
    for binding in $bindings
        set -l parts (string split -m1 = -- $binding)
        if test (count $parts) -ne 2; or test -z "$parts[1]"; or test -z "$parts[2]"
            echo "with-secret: invalid binding '$binding'; expected NAME=ENTRY" >&2
            return 2
        end
        set -l name $parts[1]
        if not string match -qr '^[A-Za-z_][A-Za-z0-9_]*$' -- $name
            echo "with-secret: invalid variable name '$name'" >&2
            return 2
        end
        set -a names $name
        set -a entries $parts[2]
    end

    command -q gopass
    or begin
        echo 'with-secret: gopass is not installed' >&2
        return 1
    end

    # Collect every secret before exporting any, so a failed lookup leaves no
    # partial environment behind. string collect keeps multi-line values whole;
    # pipestatus keeps gopass's exit code through the pipe.
    set -l secrets
    for entry in $entries
        set -l secret (command gopass show -o -- $entry | string collect)
        set -l st $pipestatus[1]
        if test $st -ne 0
            return $st
        end
        if test -z "$secret"
            echo "with-secret: gopass entry '$entry' is empty" >&2
            return 1
        end
        set -a secrets $secret
    end

    for i in (seq (count $names))
        # Function-local and exported: children inherit it, the shell drops it
        # on return. It travels in the environment, never argv, so ps cannot
        # show it.
        set -x $names[$i] "$secrets[$i]"
    end

    command $cmd
    return $status
end
