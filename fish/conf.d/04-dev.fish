# 04-dev.fish — developer toolchain hooks (uv auto-venv). Interactive only.
#
# Python: entering a directory that is (or is inside) a uv project → the
# project's .venv is activated; leaving it → deactivated. Details, rules and
# errors handled: functions/__uv_auto_venv.fish.
# Toggle:  set -U fish_auto_venv 0
#
# Go / Rust / Bun / Deno need no per-shell hook: their locations are env
# vars in ~/.config/environment.d (read by fish, systemd and sh alike) and
# their bin dirs are on PATH via 01-path.fish.
#
# Errors handled: the hook itself cannot fail the shell — a function that
# errors inside an event handler prints one message and the prompt continues.

if not status is-interactive
    return
end

function __dev_on_pwd_change --on-variable PWD --description 'Run dev hooks after cd'
    __uv_auto_venv
end

# Also once at shell start: kitty opens INSIDE a project directory.
__uv_auto_venv
