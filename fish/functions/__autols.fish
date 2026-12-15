function __autols --description 'List the new directory after an interactive PWD change'
    status is-command-substitution; and return 0
    command -q eza; or return 0
    command eza --group-directories-first --icons=auto .
end
