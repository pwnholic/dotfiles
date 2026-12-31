function __uv_venv_activate --description 'Activate a uv virtualenv and record ownership' --argument-names venv
    set -l new_path $venv/bin
    for p in $PATH
        test "$p" = "$venv/bin"; and continue
        set -a new_path $p
    end
    set -gx PATH $new_path
    set -gx VIRTUAL_ENV $venv
    set -g __UV_VENV_ACTIVE $venv
end
