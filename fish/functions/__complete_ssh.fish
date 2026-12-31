function __complete_ssh --description 'Complete scp-style user@host:path targets'
    set -l input (commandline -ct)
    if string match -q '*@*:*' -- $input
        __complete_ssh_paths $input
    else if string match -q '*@*' -- $input
        __complete_ssh_servers $input
    else
        __fish_complete_path $input
    end
end
