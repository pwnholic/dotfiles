# 24-atuin.fish — history search: Ctrl-R, and `/` in vi normal (31-bindings).
# Interactive only.
#
# ORDER MATTERS: runs AFTER 23-fzf.fish on purpose. `fzf --fish` binds its
# own fzf-history-widget to Ctrl-R with no opt-out flag; loading atuin last
# lets atuin win Ctrl-R. (--disable-up-arrow keeps fish's native up-arrow.)
#
# Init output is cached by __tool_init (functions/__tool_init.fish).
#
# Errors handled (all inside __tool_init):
#   - atuin not installed               → fzf's Ctrl-R history widget stays
#   - init fails / cache stale          → regenerated or skipped
#
# Verify it loaded:  bind -M insert \cr   → "_atuin_search"

if not status is-interactive
    return
end

__tool_init atuin atuin init fish --disable-up-arrow
