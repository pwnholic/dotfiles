function __uv_venv_remove_path --description 'Remove a directory from PATH'
    set -l dir $argv[1]
    set -l new_path
    for p in $PATH
        test "$p" = "$dir"; and continue
        set -a new_path $p
    end
    set -gx PATH $new_path
end

function __uv_venv_deactivate --description 'Deactivate the auto-activated uv virtualenv'
    set -q __UV_VENV_ACTIVE; or return 0
    __uv_venv_remove_path $__UV_VENV_ACTIVE/bin
    set -e VIRTUAL_ENV
    set -e __UV_VENV_ACTIVE
end

function __uv_venv --description 'Activate the nearest uv virtualenv, creating it from uv.lock'
    set -l create 1
    test "$argv[1]" = --no-create; and set create 0

    if set -q VIRTUAL_ENV
        if not set -q __UV_VENV_ACTIVE
            return 0
        end
        if test "$VIRTUAL_ENV" != "$__UV_VENV_ACTIVE"
            __uv_venv_remove_path $__UV_VENV_ACTIVE/bin
            set -e __UV_VENV_ACTIVE
            return 0
        end
    end

    __uv_venv_deactivate

    set -l dir $PWD
    set -l venv
    set -l lock_dir
    while true
        if test -z "$venv"; and test -x "$dir/.venv/bin/python"
            set venv $dir/.venv
        end
        if test -z "$lock_dir"; and test "$dir" != "$HOME"; and test -f "$dir/uv.lock"
            set lock_dir $dir
        end
        if test -n "$venv"; or test "$dir" = "$HOME"; or test -d "$dir/.git"
            break
        end
        set -l parent (path dirname $dir)
        test "$parent" = "$dir"; and break
        set dir $parent
    end

    if test -z "$venv"; and test $create -eq 1; and test -n "$lock_dir"; and test ! -e "$lock_dir/.venv"; and command -q uv
        set -l candidate $lock_dir/.venv
        uv venv "$candidate"
        or return 0
        test -x "$candidate/bin/python"; or return 0
        set venv $candidate
    end

    test -n "$venv"; or return 0

    set -l new_path $venv/bin
    for p in $PATH
        test "$p" = "$venv/bin"; and continue
        set -a new_path $p
    end
    set -gx PATH $new_path
    set -gx VIRTUAL_ENV $venv
    set -g __UV_VENV_ACTIVE $venv
end
