# Map palette tokens onto fish's color variables.
if not status is-interactive
    return 0
end

set -g fish_color_normal $__palette_fg
set -g fish_color_command $__palette_blue_bright --bold
set -g fish_color_keyword $__palette_orange
set -g fish_color_param $__palette_fg
set -g fish_color_quote $__palette_green
set -g fish_color_redirection $__palette_yellow
set -g fish_color_end $__palette_cyan
set -g fish_color_error $__palette_red_bright --bold
set -g fish_color_comment $__palette_comment --italics
set -g fish_color_escape $__palette_cyan
set -g fish_color_operator $__palette_salmon
set -g fish_color_autosuggestion $__palette_muted --italics

set -g fish_color_selection $__palette_fg --background=$__palette_selection_bg
set -g fish_color_search_match $__palette_bg --background=$__palette_accent
set -g fish_color_cancel $__palette_red_bright --reverse
set -g fish_color_history_current --bold

set -g fish_color_cwd $__palette_accent --bold
set -g fish_color_cwd_root $__palette_red_bright --bold
set -g fish_color_user $__palette_green
set -g fish_color_host $__palette_fg
set -g fish_color_host_remote $__palette_yellow
set -g fish_color_status $__palette_bg --background=$__palette_red
set -g fish_color_status_0 $__palette_bg --background=$__palette_green
set -g fish_color_valid_path $__palette_green --underline
set -g fish_color_vcs $__palette_fg

set -g fish_color_hg_added $__palette_green_alt
set -g fish_color_hg_clean $__palette_green_alt
set -g fish_color_hg_copied $__palette_magenta
set -g fish_color_hg_deleted $__palette_red_alt
set -g fish_color_hg_dirty $__palette_yellow
set -g fish_color_hg_modified $__palette_blue
set -g fish_color_hg_renamed $__palette_magenta
set -g fish_color_hg_unmerged $__palette_red_alt
set -g fish_color_hg_untracked $__palette_fg

set -g fish_pager_color_completion $__palette_fg
set -g fish_pager_color_description $__palette_muted
set -g fish_pager_color_prefix $__palette_accent --bold
set -g fish_pager_color_progress $__palette_accent --bold
set -g fish_pager_color_selected_background --background=$__palette_selection_bg
