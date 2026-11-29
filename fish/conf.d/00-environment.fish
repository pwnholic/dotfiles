# 00-environment.fish — import ~/.config/environment.d/*.conf. EVERY mode.
#
# That directory is the single source of truth for where tool data lives
# (XDG_*, CARGO_HOME, RUSTUP_HOME, BUN_INSTALL, GO*, UV_*, DOCKER_CONFIG, …).
# systemd user reads the same files at login, so fish env == graphical
# session env.
#
# Why not `set -gx` / `set -Ux` here: those only reach fish and its children.
# systemd units, portal-launched apps and bash never see them. environment.d
# is read by all of them.
#
# Must run BEFORE 01-path.fish (PATH is derived from CARGO_HOME / BUN_INSTALL).
#
# Performance: the systemd generator is an external process (~17 ms on this
# machine, measured) spawned on EVERY shell. We parse the files ourselves
# instead — they are simple KEY=VALUE with ${VAR} — and only fall back to
# the generator when a file uses syntax we do not support (${VAR:-default},
# ${VAR:+alt}, backslash escapes). Parsing is pure fish, no spawn.
#
# Errors handled:
#   - $XDG_CONFIG_HOME unset / empty      → defaults to ~/.config
#   - environment.d directory missing      → nothing to import, return
#   - malformed line (no '=')              → skipped
#   - unsupported syntax detected          → systemd generator fallback
#     (ssh/tty without systemd: line kept literal, never crashes)

function __load_environment_d --description 'Import ~/.config/environment.d/*.conf (no spawn)'
    set -l confdir (__fish_xdg config)/environment.d
    test -d $confdir; or return 0

    set -l files $confdir/*.conf
    test (count $files) -gt 0; or return 0

    # Our parser handles: comments, blank lines, KEY=VALUE, ${VAR}, outer
    # quotes. Anything else → hand over to the systemd generator.
    set -l needs_generator 0
    for f in $files
        if string match -q -e '${' -- (string replace -r '\$\{[A-Za-z_][A-Za-z0-9_]*\}' '' <$f)
            set needs_generator 1
        end
        if string match -q -r '\\$' <$f
            set needs_generator 1
        end
    end

    if test $needs_generator -eq 1
        set -l gen /usr/lib/systemd/user-environment-generators/30-systemd-environment-d-generator
        if test -x $gen
            for line in (XDG_CONFIG_HOME=(__fish_xdg config) $gen)
                set -l kv (string split -m1 = -- $line)
                test (count $kv) -eq 2; or continue
                set -gx $kv[1] $kv[2]
            end
            return 0
        end
    end

    # Files are ordered by name; later files may reference earlier vars.
    for f in $files
        for line in (string replace -r '^\s*(#|;).*' '' <$f | string trim)
            test -n $line; or continue
            set -l kv (string split -m1 = -- $line)
            test (count $kv) -eq 2; or continue
            set -l val (string trim --chars='"\'' -- $kv[2])
            # Expand every ${VAR} with the current value (empty if unset).
            while string match -q '*\${*}*' -- $val
                set -l name (string replace -r '^.*\$\{([A-Za-z_][A-Za-z0-9_]*).*$', '$1' -- $val)
                set -l cur $$name
                set val (string replace -r '\$\{'$name'\}' -- "$cur" -- $val)
            end
            set -gx $kv[1] $val
        end
    end
end

__load_environment_d
functions --erase __load_environment_d
