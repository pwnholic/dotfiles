# Activate the nearest uv virtualenv after an interactive directory change.
if not status is-interactive
    return 0
end

function __uv_venv_on_pwd --on-variable PWD
    __uv_venv
end

__uv_venv --no-create
