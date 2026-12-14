# Interactive-only: vi key bindings and the per-terminal GPG tty.
# GPG_TTY is the one exported variable fish owns; environment.d has no tty.
if not status is-interactive
    return 0
end

# The prompt already identifies the shell; skip fish's default welcome banner.
set -g fish_greeting

if isatty stdin
    set -gx GPG_TTY (tty)
end

# Must run before 15-fzf.fish: fzf --fish resets every binding.
fish_vi_key_bindings

# Fish 4.9 ships no alt-backspace binding; restore word deletion.
bind alt-backspace backward-kill-word
