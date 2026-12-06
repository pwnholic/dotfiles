# fish-config — inspect and check the fish configuration.
#
# Usage:
#   fish-config check    parse every config file; report the first error with
#                        its file and line. Exit 1 if anything is broken.
#   fish-config status   show what is loaded in THIS shell: prompt, tools,
#                        vi mode, key owners, PATH entries, abbr count.
#   fish-config edit     open the config dir in $EDITOR (nvim).
#   fish-config reload   re-source every conf.d file in the current shell.
#
# Why `check` exists: fish parses ALL of conf.d before running any of it, so
# ONE syntax error silently cancels the entire config (no PATH, no tools, no
# prompt) — config.fish included. A conf.d "smoke test" can never catch that
# because it is cancelled too. Run this after every edit instead.
#
# Errors handled:
#   - $EDITOR unset            → falls back to nvim, then vi
#   - no config dir            → clear message, exit 1
#   - a file fails to parse    → `fish -n` output shown verbatim, exit 1

function fish-config --description 'Inspect and check the fish configuration'
    set -l cmd status
    test (count $argv) -ge 1; and set -l cmd $argv[1]
    set -l dir $__fish_config_dir
    test -d $dir; or begin
        echo "fish-config: config dir not found: $dir" >&2
        return 1
    end

    switch $cmd
        case check
            set -l bad 0
            for f in $dir/config.fish $dir/conf.d/*.fish $dir/functions/*.fish
                set -l out (fish -n $f 2>&1)
                if test $status -ne 0
                    echo "$out" >&2
                    set bad (math $bad + 1)
                end
            end
            if test $bad -eq 0
                echo "OK: "(count $dir/config.fish $dir/conf.d/*.fish $dir/functions/*.fish)" files parse"
            else
                echo "fish-config: $bad file(s) fail to parse — fish would skip the WHOLE config" >&2
                return 1
            end

        case status
            echo "config dir : $dir"
            echo "fish       : $FISH_VERSION"
            echo "prompt     : "(functions fish_prompt 2>/dev/null | head -1 | string replace -r '^# Defined in ' '' | string replace -r ' @ line.*' '')
            echo "atuin      : "(functions -q _atuin_search; and echo loaded; or echo "not loaded")
            echo "fzf        : "(functions -q fzf-file-widget; and echo loaded; or echo "not loaded")
            echo "zoxide     : "(type -q z; and echo loaded; or echo "not loaded")
            echo "vi mode    : "(test "$fish_key_bindings" = fish_vi_key_bindings; and echo on; or echo off)
            echo "Ctrl-R     : "(bind -M insert \cr 2>/dev/null | string replace -r '^bind -M insert ctrl-r ' '' | string replace -r '^bind .* ' '' | head -1)
            echo "/ (normal) : "(bind -M default / 2>/dev/null | string replace -r '^bind .* ' '' | head -1)
            echo "abbr       : "(abbr --show 2>/dev/null | count)
            set -l off
            for t in starship fzf atuin zoxide direnv fnm vi
                __fish_enabled $t; or set -a off $t
            end
            echo "disabled   : "(test (count $off) -gt 0; and string join ', ' $off; or echo none)
            echo "PATH       :"
            for p in $PATH
                echo "  $p"
            end

        case edit
            set -l ed $EDITOR
            test -n "$ed"; or set -l ed nvim
            type -q $ed; or set -l ed vi
            $ed $dir

        case reload
            for f in $dir/conf.d/*.fish
                fish -n $f 2>/dev/null; and source $f
            end
            echo "reloaded "(count $dir/conf.d/*.fish)" conf.d files"

        case '*'
            echo "usage: fish-config check | status | edit | reload" >&2
            return 1
    end
end
