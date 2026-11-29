# 23-fzf.fish — fuzzy picker: Ctrl-T files, Alt-C dirs. Interactive only.
#
# Palette and FZF_*_COMMAND come from 02-universal.fish (universal vars).
# fzf --fish also binds Ctrl-R to its own history widget; 24-atuin.fish runs
# after this file and takes Ctrl-R back, so fzf's history binding is only
# a fallback when atuin is not installed. The extra Ctrl-O picker and the
# vi-normal `/` binding live in 31-bindings.fish.
# Init output is cached by __tool_init (functions/__tool_init.fish).
#
# ORDER: must run AFTER 20-vi-mode.fish (fzf only binds in insert mode).
#
# Errors handled (all inside __tool_init):
#   - fzf not installed                 → Ctrl-T/Alt-C do nothing, no error
#   - init fails / cache stale          → regenerated or skipped
#
# Verify it loaded:  functions -q fzf-file-widget

if not status is-interactive
    return
end

__tool_init fzf fzf --fish
