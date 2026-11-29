# fish_should_add_to_history — fish 4 hook: return 1 to EXCLUDE a command
# from history. Keeps noise out: bare ls/cd/pwd/clear (with or without
# arguments), and anything starting with `secrets` (keys must never land in
# history).
#
# Lives in functions/ (autoloaded): this is a pre-existing fish event
# function, so defining it in conf.d via `functions -c` fails ("already
# exists"). An autoload file is the supported override.
#
# Errors handled:
#   - empty $argv (hook called with nothing) → nothing to decide, keep (0)
#   - $argv arrives as a list                → joined first so multi-word
#     commands match as one string

function fish_should_add_to_history --description 'Keep noise and secrets out of history'
    set -l cmd (string join ' ' -- $argv)
    test -n "$cmd"; or return 0

    string match -qr '^\s*(ls|ll|la|lt|cd|pwd|clear|exit|bg|fg|history)(\s|$)' -- $cmd; and return 1
    string match -qr '^\s*secrets(\s|$)' -- $cmd; and return 1
    return 0
end
