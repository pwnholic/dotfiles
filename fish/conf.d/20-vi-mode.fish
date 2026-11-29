# 20-vi-mode.fish — vi key bindings (normal/insert like nvim).
# Interactive only.
#
# ORDER MATTERS: this file runs before 23-fzf.fish on purpose. `fzf --fish`
# binds keys in `insert` mode and does NOT install vi mode; if vi mode were
# installed afterwards it would wipe fzf's bindings.
#
# Custom keys (Ctrl-F, Ctrl-Z, Ctrl-L, Alt-., Ctrl-O, `/`) live in
# 31-bindings.fish so they are applied after every tool has bound its own.
#
# Errors handled: none needed — `fish_vi_key_bindings` is a fish builtin.

if not status is-interactive
    return
end

fish_vi_key_bindings
