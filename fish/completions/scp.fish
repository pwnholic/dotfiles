# Remote targets only: leave local-path completion to fish's defaults.
complete -c scp -f -a '(__complete_ssh)' -n 'string match -q "*@*" -- (commandline -ct)'
