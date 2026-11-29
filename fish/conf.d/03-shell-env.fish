# 03-shell-env.fish — per-shell environment (interactive only).
#
# These cannot be universal (02-universal.fish) because they are different
# in every shell: GPG_TTY is this shell's terminal, and the secrets file
# must be read fresh so keys exported by another shell show up here.
#
# The secrets env file path is defined ONCE in functions/secrets.fish
# (__fish_secrets_file); this file only reads it.
#
# Errors handled:
#   - `tty` fails (fish -c, ssh -T, systemd-run) → GPG_TTY UNSET, never set
#     to the garbage string "not a tty" (pinentry would choke on it)
#   - env file not a regular file, not ours, or mode ≠ 600 → skipped
#   - env file unparsable → fish prints the error once, shell continues
#
# NB: fish has no `\` line-continuation inside `if` — it splits the
# statement and `test` receives a bare `and`. Keep each condition on one
# line, or nest.

if not status is-interactive
    return
end

# ---- GPG: pinentry needs a valid tty -----------------------------------
set -l __tty (tty 2>/dev/null)
if test $status -eq 0; and test -n "$__tty"
    set -gx GPG_TTY $__tty
else
    set -e GPG_TTY
end
set -e __tty

# ---- Secrets (see functions/secrets.fish) -------------------------------
set -l __secrets_env (__fish_secrets_file)
set -l __ok 0
if test -f "$__secrets_env"; and test -O "$__secrets_env"
    if test (stat -c %a "$__secrets_env" 2>/dev/null) = 600
        set __ok 1
    end
end

if test $__ok -eq 1
    source "$__secrets_env"
end
