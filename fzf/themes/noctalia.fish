set -l fzf_theme_opts "\
--color=bg+:#141821
--color=bg:#0d1017
--color=spinner:#e6b450
--color=hl:#d95757
--color=fg:#bfbdb6
--color=header:#d95757
--color=info:#e6b450
--color=pointer:#e6b450
--color=marker:#5a6378
--color=fg+:#bfbdb6
--color=prompt:#e6b450
--color=hl+:#d95757
--color=selected-bg:#1b1f29
--color=border:#172e51
--color=label:#bfbdb6"

if set -q FZF_DEFAULT_OPTS[1]; and test -n "$FZF_DEFAULT_OPTS"
    set -Ux FZF_DEFAULT_OPTS "$FZF_DEFAULT_OPTS
$fzf_theme_opts"
else
    set -Ux FZF_DEFAULT_OPTS "$fzf_theme_opts"
end
