function __uv_venv_deactivate --description 'Deactivate the auto-activated uv virtualenv'
    set -q __UV_VENV_ACTIVE; or return 0
    __uv_venv_remove_path $__UV_VENV_ACTIVE/bin
    set -e VIRTUAL_ENV
    set -e __UV_VENV_ACTIVE
end
