function __gopass_env_run --description 'Exec an app with the env/ prefix from gopass injected'
    set -l app $argv[1]
    set -l args $argv[2..]

    if test -z "$app"
        echo 'usage: __gopass_env_run APP [ARG...]' >&2
        return 2
    end

    if not string match -qr '^[A-Za-z0-9._-]+$' -- $app
        echo "__gopass_env_run: invalid app name '$app'" >&2
        return 2
    end

    if not command -q gopass
        echo '__gopass_env_run: gopass is not installed' >&2
        return 127
    end

    # -s resolves only external commands, so this never matches the wrapper
    # function that called us and cannot recurse into it.
    if not command -s -- $app >/dev/null 2>&1
        echo "__gopass_env_run: '$app' is not an external command" >&2
        return 127
    end

    # --exec replaces gopass with the target, so the secret env lives only in
    # that process tree and never in the interactive shell.
    command gopass env --keep-case --exec env -- $app $args
end
