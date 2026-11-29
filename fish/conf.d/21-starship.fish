# 21-starship.fish — prompt. Interactive only.
#
# starship draws fish_prompt (and fish_right_prompt). Config, if any:
# ~/.config/starship.toml. Init output is cached by __tool_init
# (functions/__tool_init.fish) — see that file for the cache invariants.
#
# Errors handled (all inside __tool_init):
#   - starship not installed            → fish's default prompt stays
#   - cache corrupt / stale             → regenerated atomically
#   - starship init fails               → default prompt, shell works
#
# Verify it loaded:  functions fish_prompt | head -1
#   → "# Defined in ~/.cache/fish/starship.fish @ line N"

if not status is-interactive
    return
end

__tool_init starship starship init fish --print-full-init
