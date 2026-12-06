# fish_title — terminal/tab title: `<dir>: <command>`, or `<dir>` when idle.
# fish calls this on every prompt and on command start.
#
# Lives in functions/ (autoloaded) rather than conf.d because `fish_title`
# is a pre-existing builtin: `functions -c` refuses to overwrite it, and
# defining it here is the idiomatic way to override a fish event function.
#
# Errors handled:
#   - `$_` empty (first prompt, startup)      → treated as idle
#   - `prompt_pwd` unavailable (shouldn't be) → basename $PWD
#   - very long command (pipes, scripts)      → first word only, truncated to
#     40 chars so the title never floods the terminal with escape sequences

function fish_title --description 'Terminal title: dir + running command'
    set -l cmd $_
    set -l dir (prompt_pwd 2>/dev/null)
    test -n "$dir"; or set -l dir (basename $PWD 2>/dev/null)

    if test -z "$cmd"; or test "$cmd" = fish
        echo $dir
        return
    end

    set -l short (string split -m1 ' ' -- $cmd)[1]
    if test (string length -- $short) -gt 40
        set short (string sub -l 37 -- $short)'...'
    end
    echo "$dir: $short"
end
