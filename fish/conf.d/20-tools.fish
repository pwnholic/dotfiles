# 20-tools.fish -- prompt and tool integrations. Interactive only.
#
# Order matters: fzf binds Ctrl-R for its history widget with no opt-out;
# atuin loads after it so atuin owns Ctrl-R. zoxide, fnm and direnv do not
# bind Ctrl-R and load afterwards.
#
# __tool_init (functions/__tool_init.fish) caches static init output under
# $XDG_CACHE_HOME/fish and regenerates it only when the binary changes. fnm
# is not cached: its init creates a per-shell multishell directory.

if not status is-interactive
    return
end

__tool_init starship starship init fish --print-full-init
__tool_init fzf fzf --fish
__tool_init atuin atuin init fish --disable-up-arrow
__tool_init zoxide zoxide init fish
__tool_init direnv direnv hook fish

if type -q fnm
    fnm env --use-on-cd --shell fish | source
end
