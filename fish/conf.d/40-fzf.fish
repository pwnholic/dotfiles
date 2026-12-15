# fzf interactive config and key bindings: Ctrl-T files, Alt-C directories.
# Load order: after 10-interactive.fish (fzf resets bindings),
# before 43-atuin.fish (atuin owns Ctrl-R).
if not status is-interactive
    return 0
end

command -q fzf; or return 0

set -l fzf_preview (command -v fzf-preview)
set -l preview_args
if test -n "$fzf_preview"
    set preview_args --preview "'$fzf_preview {}'" --preview-window=right,55%,border-left
end

set -l colors "bg+:$__palette_surface,bg:$__palette_bg,spinner:$__palette_accent,hl:$__palette_red,fg:$__palette_fg,header:$__palette_red,info:$__palette_accent,pointer:$__palette_accent,marker:$__palette_muted,fg+:$__palette_fg,prompt:$__palette_accent,hl+:$__palette_red,selected-bg:$__palette_hover,border:$__palette_muted,preview-border:$__palette_muted,label:$__palette_fg"

set -gx FZF_DEFAULT_OPTS "--color=$colors --height=~70% --layout=reverse --border=sharp --info=inline-right $preview_args"
set -gx FZF_CTRL_T_COMMAND "fd --type f --hidden --exclude .git"
set -gx FZF_CTRL_T_OPTS "--preview 'bat --style=numbers --color=always --line-range :500 {}'"
set -gx FZF_ALT_C_COMMAND "fd --type d --hidden --exclude .git"
set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level=2 --color=always {}'"

command fzf --fish | source
