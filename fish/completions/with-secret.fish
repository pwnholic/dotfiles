# with-secret VAR ENTRY CMD [ARG...]
complete -c with-secret -f

# Second argument: a gopass entry.
complete -c with-secret -n 'test (count (commandline -opc)) -eq 2' -a '(gopass list --flat)'

# From the third argument on: complete the wrapped command and its own arguments.
complete -c with-secret -n 'test (count (commandline -opc)) -ge 3' -a '(__fish_complete_subcommand --fcs-skip=3)'
