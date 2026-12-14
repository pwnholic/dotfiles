function __complete_ssh_paths --description 'Complete the path part of user@host:path'
    set -l input $argv[1]
    set -l parts (string split -m1 ':' -- $input)
    test (count $parts) -eq 2; or return 0
    set -l target $parts[1]
    set -l path_part $parts[2]

    set -l glob
    if string match -q '/*' -- $path_part
        set glob "$path_part*"
    else if string match -q '.*' -- $path_part
        set -l rest (string sub -s 2 -- $path_part)
        set glob ".*$rest*"
    else
        set glob "*$path_part*"
    end

    # The pattern crosses a shell boundary; single-quote it for the remote sh.
    set -l safe (string replace -a "'" "'\\''" -- $glob)
    set -l paths (command ssh -o BatchMode=yes -o ConnectTimeout=1 $target \
        "ls -Adp -- '$safe'" 2>/dev/null)

    set -l prefix (string sub -l (math (string length $input) - (string length $path_part)) -- $input)
    for path in $paths
        printf '%s%s\n' $prefix $path
    end
end
