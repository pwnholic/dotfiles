# __fish_secrets_file — path of the session-wide secrets env file.
#
# One definition shared by the writer (functions/secrets.fish) and the
# reader (conf.d/03-shell-env.fish). Lives in its own autoload file because
# fish autoloads `functions/<name>.fish` per FUNCTION name: a helper defined
# inside secrets.fish is only available after `secrets` itself was loaded.
#
# Location: $XDG_RUNTIME_DIR/fish-secrets.env (RAM, mode 600, gone at
# logout). Without $XDG_RUNTIME_DIR (ssh without pam_systemd) → cache dir,
# still mode 600 — safe, just not auto-removed at logout.
#
# Errors handled: none needed — pure path computation, never touches disk.

function __fish_secrets_file --description 'Path of the session secrets env file'
    if test -n "$XDG_RUNTIME_DIR"; and test -d "$XDG_RUNTIME_DIR"
        echo $XDG_RUNTIME_DIR/fish-secrets.env
    else
        echo (__fish_xdg cache)/fish/secrets.env
    end
end
