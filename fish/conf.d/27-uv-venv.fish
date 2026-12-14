# Activate the nearest uv virtualenv after an interactive directory change.
if not status is-interactive
    return 0
end

source $__fish_config_dir/functions/__uv_venv.fish

function __uv_venv_on_pwd --on-variable PWD
    __uv_venv
end

__uv_venv --no-create
