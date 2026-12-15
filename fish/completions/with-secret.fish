# with-secret NAME=ENTRY... -- CMD [ARG...]
complete -c with-secret -f

# Gopass entry for the current NAME= value.
complete -c with-secret -n 'string match -q "*=*" -- (commandline -ct)' -a '(gopass list --flat | string replace -r "^" (string replace -r "=.*" "=" -- (commandline -ct)))'

# Once -- is present, complete the wrapped command and its own arguments.
complete -c with-secret -n 'contains -- -- (commandline -opc)' -a '(__fish_complete_subcommand)'
