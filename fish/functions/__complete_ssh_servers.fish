function __complete_ssh_servers --description 'Complete user@server using known_hosts'
    set -l input $argv[1]
    set -l known_hosts ~/.ssh/known_hosts
    set -q argv[2]; and set known_hosts $argv[2]
    test -r $known_hosts; or return 0

    set -l server_part (string replace -r '^[^@]*@' '' -- $input)
    set -l prefix (string sub -l (math (string length $input) - (string length $server_part)) -- $input)

    set -l servers
    while read -l line
        # Each line is: host[,host...] keytype key
        set -l field (string split -m1 ' ' -- $line)[1]
        test -n "$field"; or continue
        # Hashed entries cannot be completed.
        string match -q '|*' -- $field; and continue
        for host in (string split ',' -- $field)
            set -a servers (string replace -r '^.*@' '' -- $host)
        end
    end <$known_hosts

    set -q servers[1]; or return 0
    for server in (printf '%s\n' $servers | sort -u)
        printf '%s%s:\n' $prefix $server
    end
end
