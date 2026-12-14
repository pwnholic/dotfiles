# Remote targets only: leave host-only completion to fish's defaults.
complete -c ssh -f -a '(__complete_ssh)' -n 'string match -q "*@*" -- (commandline -ct)'
