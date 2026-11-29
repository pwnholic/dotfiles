# __uv_auto_venv — activate the project's uv virtualenv on `cd`.
#
# Triggered from conf.d/04-dev.fish on every PWD change. Rules:
#   - project root = nearest ancestor of $PWD containing pyproject.toml or
#     .python-version (stops at $HOME), so `cd src/pkg` still works
#   - `.venv/` present and created by uv (`uv = …` in .venv/pyvenv.cfg)
#     → sourced; a venv from another tool is left alone
#   - `.venv/` absent but pyproject.toml present → created with `uv sync`
#     (installs deps from uv.lock / pyproject), then activated
#   - leaving the project tree → `deactivate` (only if WE activated it)
#   - never inside uv tool dirs, or when uv is missing
#
# Toggle off:  set -U fish_auto_venv 0
#
# Performance: the project-root walk is pure fish (no process), so the
# common case — shell opened outside any project — costs ~1 ms. `type -q
# uv` is checked only AFTER a project was found.
#
# Errors handled:
#   - uv not installed                       → nothing happens
#   - `uv sync` fails (bad lock, no network) → message once, no venv, no crash
#   - .venv exists but broken (no activate.fish) → skipped with a hint
#   - VIRTUAL_ENV set by something else      → respected, never deactivated by us
#   - nested project (sub-package with own pyproject) → innermost wins
#
# NB: never write `A; or B; and return` — when A succeeds, B is skipped with
#     status 0 and `and return` fires. Use explicit `if` blocks.
# NB: a command substitution is NOT expanded inside double quotes.
# NB: `string match` is GLOB by default; `^` needs `-r` (regex).

function __uv_auto_venv --description 'Activate uv virtualenv when entering a project'
    if set -q fish_auto_venv[1]
        return
    end

    # ---- find the project root (cheap: pure fish, no subprocess) ---------
    set -l dir $PWD
    set -l root ''
    while test "$dir" != /
        if test -f "$dir/pyproject.toml"; or test -f "$dir/.python-version"
            set root $dir
            break
        end
        test "$dir" = $HOME; and break
        set dir (path dirname $dir)
    end

    # ---- left the previous project → deactivate ---------------------------
    if test -n "$__uv_auto_venv_active"
        set -l still_inside 0
        if test -n "$root"
            test "$root" = "$__uv_auto_venv_active"; and set still_inside 1
            string match -q "$__uv_auto_venv_active/*" -- $root; and set still_inside 1
        end
        if test $still_inside -eq 0
            functions -q deactivate; and deactivate
            set -e __uv_auto_venv_active
        end
    end

    # Common case: not in a project. Nothing else to do — no process spawned.
    test -n "$root"; or return 0
    test -n "$VIRTUAL_ENV"; and return 0

    # Only now is it worth checking for uv.
    if not type -q uv
        return 0
    end
    # Never manage venvs inside uv's own tool/python dirs.
    set -l uv_root (__fish_xdg data)/uv
    string match -q "$uv_root/*" -- $PWD; and return 0

    # ---- create when missing ---------------------------------------------
    set -l venv $root/.venv
    if not test -d $venv
        echo "uv: creating .venv in "(path basename $root)" (uv sync)…" >&2
        if not uv sync --project $root 2>/dev/null
            echo "uv: 'uv sync' failed in $root — run it manually to see the error" >&2
            return 1
        end
    end

    # ---- activate only venvs uv made ------------------------------------
    if not test -f $venv/bin/activate.fish
        echo "uv: $venv has no activate.fish — skipped" >&2
        return 1
    end
    if test -f $venv/pyvenv.cfg; and not string match -q -r '^uv = ' <$venv/pyvenv.cfg
        return 0
    end

    source $venv/bin/activate.fish
    set -g __uv_auto_venv_active $root
end
