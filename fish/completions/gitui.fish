# gitui ships no completion; flags taken from `gitui --help` (0.28.1).
complete -c gitui -f

complete -c gitui -s k -l key-bindings -rF -d 'Use a custom keybindings file'
complete -c gitui -s s -l key-symbols -rF -d 'Use a custom symbols file'
complete -c gitui -s t -l theme -rF -d 'Theme file loaded from the config directory'
complete -c gitui -l logging -d 'Store logging output into a file (in the cache directory by default)'
complete -c gitui -l logfile -rF -d 'Store logging output into the specified file (implies --logging)'
complete -c gitui -l watcher -d 'Use the notify-based file system watcher (faster, can misbehave)'
complete -c gitui -l bugreport -d 'Generate a bug report'
complete -c gitui -s f -l file -rF -d 'Select the file in the file tab'
complete -c gitui -s d -l directory -xa '(__fish_complete_directories (commandline -ct))' -d 'Set the git directory'
complete -c gitui -s w -l workdir -xa '(__fish_complete_directories (commandline -ct))' -d 'Set the working directory'
complete -c gitui -s h -l help -d 'Print help'
complete -c gitui -s V -l version -d 'Print version'
