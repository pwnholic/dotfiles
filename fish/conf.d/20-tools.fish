# 20-tools.fish -- prompt and tool integrations. Interactive only.
#
# One guarded section per tool. Turn a tool off with its universal
# variable, e.g. `set -U fish_no_atuin 1` (fzf then keeps Ctrl-R);
# `fish-config status` lists what is off. __fish_enabled lives in
# functions/__fish_enabled.fish because several files need it.
#
# Order matters: fzf binds Ctrl-R for its history widget with no opt-out;
# atuin loads after it so atuin owns Ctrl-R. zoxide and direnv do not
# bind Ctrl-R and load afterwards.
#
# __tool_init (functions/__tool_init.fish) caches static init output under
# $XDG_CACHE_HOME/fish and regenerates it only when the binary changes.
# fnm is not cached: its init creates a per-shell multishell directory.

if not status is-interactive
    return
end

if __fish_enabled starship
    __tool_init starship starship init fish --print-full-init
end

if __fish_enabled fzf
    __tool_init fzf fzf --fish
end

if __fish_enabled atuin
    __tool_init atuin atuin init fish --disable-up-arrow
end

if __fish_enabled zoxide
    __tool_init zoxide zoxide init fish
end

if __fish_enabled direnv
    __tool_init direnv direnv hook fish
end

if __fish_enabled fnm; and type -q fnm
    fnm env --use-on-cd --shell fish | source
end
