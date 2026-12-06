# secrets — load API keys from `pass` into this shell AND a session-wide
# env file (RAM-only, mode 600, gone at logout) that every new shell reads.
#
# Usage:
#   secrets              → export every registered key
#   secrets surplus      → export only SURPLUS_API_KEY (any registered name)
#   secrets --list       → show registered keys without touching pass
#
# Registry: ~/.config/fish/secrets.list — `name<TAB>pass-path<TAB>VAR`.
# To add a secret: add one line there. Nothing in this function changes.
#
# Startup stays fast: no gpg/pass subprocess until this function is called;
# new shells only read the plain env file (microseconds). The path is defined
# once in conf.d/00-environment.fish (__fish_secrets_env) and read at startup
# by conf.d/10-shell.fish.
#
# Errors handled:
#   - `pass` not installed                      → message, return 127
#   - registry missing / empty / malformed line → message naming the line
#   - unknown key name                          → list valid names, return 1
#   - path missing in pass / gpg fails          → skip that key, continue
#   - env file not writable                     → key exported here only

# Read the registry into three parallel lists: names, paths, vars.
# Returns 1 and prints a message on the first malformed line.
#
# NB: `string split` does NOT interpret "\t" (neither quoting style) — the
# separator must be a real tab character. We take it from printf once.
function __secrets_registry --description 'Load secrets.list into names/paths/vars'
    set -l file $__fish_config_dir/secrets.list
    test -f $file; or begin
        echo "secrets: registry not found: $file" >&2
        return 1
    end

    set -g __secrets_names
    set -g __secrets_paths
    set -g __secrets_vars
    set -l tab (printf '\t')
    set -l n 0
    for line in (string replace -r '^\s*#.*' '' <$file | string trim)
        set n (math $n + 1)
        test -n "$line"; or continue
        set -l f (string split $tab -- $line)
        if test (count $f) -ne 3; or test -z "$f[1]"; or test -z "$f[2]"; or test -z "$f[3]"
            echo "secrets: malformed line $n in $file (need: name<TAB>path<TAB>VAR)" >&2
            return 1
        end
        set -a __secrets_names $f[1]
        set -a __secrets_paths $f[2]
        set -a __secrets_vars $f[3]
    end
end

function secrets --description 'Export API keys from pass (session-wide)'
    if not type -q pass
        echo "secrets: 'pass' is not installed (pacman -S pass)" >&2
        return 127
    end
    __secrets_registry; or return 1
    set -l names $__secrets_names
    set -l paths $__secrets_paths
    set -l vars $__secrets_vars
    set -e __secrets_names __secrets_paths __secrets_vars
    set -l file $__fish_config_dir/secrets.list

    if contains -- --list $argv; or contains -- -l $argv
        if test (count $names) -eq 0
            echo "secrets: no entries in $file"
            return 0
        end
        for i in (seq (count $names))
            printf '  %-8s → %-16s (%s)\n' $names[$i] $vars[$i] $paths[$i]
        end
        return 0
    end

    if test (count $names) -eq 0
        echo "secrets: registry is empty: $file" >&2
        return 1
    end

    # Validate names first: every argument must be registered.
    for a in $argv
        not contains -- $a $names; and begin
            echo "secrets: unknown key '$a'. Valid: "(string join ' ' $names) >&2
            return 1
        end
    end

    set -l envfile $__fish_secrets_env
    test -n "$envfile"; or set envfile (__fish_xdg cache)/fish/secrets.env
    test -d (path dirname $envfile); or mkdir -p (path dirname $envfile) 2>/dev/null

    set -l failed 0
    for i in (seq (count $names))
        set -l name $names[$i]
        set -l path $paths[$i]
        set -l var $vars[$i]
        if test (count $argv) -gt 0; and not contains -- $name $argv
            continue
        end

        set -l val (pass show $path 2>/dev/null)
        if test $status -ne 0; or test -z "$val"
            echo "secrets: failed to read '$path' from pass (check: pass show $path)" >&2
            set failed (math $failed + 1)
            continue
        end

        set -gx $var $val
        echo "secrets: $var loaded (session-wide)"

        # Persist for other shells this session: replace any old line, atomic mv.
        # Read the old file only if it exists — redirecting from a missing file
        # makes fish print "An error occurred while redirecting file".
        umask 077
        set -l tmp $envfile.tmp
        if test -f $envfile
            string match -v "set -gx $var *" <$envfile >$tmp 2>/dev/null; or true
        else
            : >$tmp 2>/dev/null; or begin
                echo "secrets: cannot write $tmp; key only in this shell" >&2
                continue
            end
        end
        echo "set -gx $var "(string escape -- $val) >>$tmp
        if not mv -f $tmp $envfile 2>/dev/null
            rm -f $tmp
            echo "secrets: cannot write $envfile; key only in this shell" >&2
        end
    end
    test $failed -eq 0
end
