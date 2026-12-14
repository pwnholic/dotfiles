# Noctalia Ayu Dark. Palette source: ~/.config/noctalia/palettes/ayu.json.
# Session colors only: no universal state and no fish_config write.
if not status is-interactive
    return 0
end

set -g fish_color_normal '#bfbdb6'
set -g fish_color_command '#59c2ff' --bold
set -g fish_color_keyword '#ff8f40'
set -g fish_color_param '#bfbdb6'
set -g fish_color_quote '#aad94c'
set -g fish_color_redirection '#fdb04c'
set -g fish_color_end '#95e6cb'
set -g fish_color_error '#f07178' --bold
set -g fish_color_comment '#5a6673' --italics
set -g fish_color_escape '#95e6cb'
set -g fish_color_operator '#f29668'
set -g fish_color_autosuggestion '#5a6378' --italics

set -g fish_color_selection '#bfbdb6' --background='#172e51'
set -g fish_color_search_match '#0d1017' --background='#e6b450'
set -g fish_color_cancel '#f07178' --reverse
set -g fish_color_history_current --bold

set -g fish_color_cwd '#e6b450' --bold
set -g fish_color_cwd_root '#f07178' --bold
set -g fish_color_user '#aad94c'
set -g fish_color_host '#bfbdb6'
set -g fish_color_host_remote '#fdb04c'
set -g fish_color_status '#0d1017' --background='#d95757'
set -g fish_color_status_0 '#0d1017' --background='#aad94c'
set -g fish_color_valid_path '#aad94c' --underline
set -g fish_color_vcs '#bfbdb6'

set -g fish_color_hg_added '#70bf56'
set -g fish_color_hg_clean '#70bf56'
set -g fish_color_hg_copied '#d0a1ff'
set -g fish_color_hg_deleted '#f06b73'
set -g fish_color_hg_dirty '#fdb04c'
set -g fish_color_hg_modified '#4fbfff'
set -g fish_color_hg_renamed '#d0a1ff'
set -g fish_color_hg_unmerged '#f06b73'
set -g fish_color_hg_untracked '#bfbdb6'

set -g fish_pager_color_completion '#bfbdb6'
set -g fish_pager_color_description '#5a6378'
set -g fish_pager_color_prefix '#e6b450' --bold
set -g fish_pager_color_progress '#e6b450' --bold
set -g fish_pager_color_selected_background --background='#172e51'
