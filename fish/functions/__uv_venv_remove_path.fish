function __uv_venv_remove_path --description 'Remove a directory from PATH' --argument-names dir
    set -l new_path
    for p in $PATH
        test "$p" = "$dir"; and continue
        set -a new_path $p
    end
    set -gx PATH $new_path
end
