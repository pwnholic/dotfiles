# venv — create a uv virtualenv in the current directory and activate it.
# Usage: venv [python version]   e.g.  venv 3.12
#
# Idempotent: if .venv exists (and was made by uv) it is reused, not rebuilt.
# Installs nothing by itself — run `uv sync` / `uv add` for dependencies.
#
# Errors handled:
#   - uv not installed            → message, return 127
#   - .venv exists from another tool → refused with a hint (never overwritten)
#   - `uv venv` fails (bad version) → uv's own error, return its status

function venv --description 'Create and activate a uv virtualenv here'
    type -q uv; or begin
        echo "venv: 'uv' is not installed (pacman -S uv)" >&2
        return 127
    end
    if test -f .venv/pyvenv.cfg; and not string match -q '^uv = ' <.venv/pyvenv.cfg
        echo "venv: ./.venv was not created by uv — remove it first or activate it by hand" >&2
        return 1
    end
    if not test -f .venv/bin/activate.fish
        uv venv $argv; or return $status
    end
    source .venv/bin/activate.fish
    echo "venv: activated "(path basename $PWD)"'s .venv ($VIRTUAL_ENV)"
end
