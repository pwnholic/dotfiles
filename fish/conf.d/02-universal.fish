# 02-universal.fish — shell-only environment via `set -Ux`, ONCE per edit.
#
# `set -Ux` (universal + export) is persisted by fish in fish_variables and
# shared by every fish shell of this user, while still being exported to
# child processes. Set once here; subsequent shells skip it entirely (the
# guard checks a sentinel), so this costs nothing after the first shell.
#
# ONLY shell-only variables go here. Anything a non-fish program reads
# (cargo, docker, go, uv, npm, rustup, CUDA) lives in ~/.config/environment.d —
# verified: `systemd-run --user` and `bash` never see universal vars.
#
# TO ADD A VARIABLE: add one `set -Ux NAME value` line in the right section
# AND bump the version in the sentinel line at the bottom (v1 → v2). New
# shells then re-apply everything. (A file-hash sentinel was tried and cost
# ~8 ms per shell — a `cksum` process — for a check that almost never fires.)
#
# Errors handled:
#   - tool missing (fd, tree) → fallback value or variable left unset

# ---- Sentinel: skip unless this file's content version changed ----------
if test "$__fish_universal_v" = v3
    return
end

# ---- Editor / pager ----------------------------------------------------
set -Ux EDITOR nvim
set -Ux VISUAL nvim
set -Ux SUDO_EDITOR nvim
set -Ux MANPAGER 'nvim +Man!'
set -Ux MANWIDTH 999
set -Ux LESS '-R -M -i -j4 --incsearch'
set -Ux LESSHISTFILE -

# ---- Projects ----------------------------------------------------------
set -Ux DEEPTUTOR_HOME $HOME/Vault/deeptutor
set -Ux OBSIDIAN_VAULT $HOME/Vault/obsidian

# ---- zread MCP ---------------------------------------------------------
set -Ux ZREAD_MODEL glm-5.3-flash
set -Ux ZREAD_LANG en

# ---- Wayland-native Chromium / Electron -------------------------------
set -Ux ELECTRON_OZONE_PLATFORM_HINT auto

# ---- fzf: Ayu Dark palette ---------------------------------------------
# FZF_*_COMMAND runs when fzf is invoked, not at startup. fd preferred,
# find as fallback (always present) — never empty.
set -Ux FZF_DEFAULT_OPTS "\
--height=60% --layout=reverse --border=rounded --info=inline-right \
--prompt=' ' --pointer='▶' --marker='✓' \
--color=bg+:#141821,bg:#0d1017,spinner:#e6b450,hl:#39bae6 \
--color=fg:#bfbdb6,header:#5a6673,info:#e6b450,pointer:#e6b450 \
--color=marker:#aad94c,fg+:#bfbdb6,prompt:#e6b450,hl+:#39bae6 \
--color=border:#1b1f29,label:#bfbdb6,query:#bfbdb6"
if type -q fd
    set -Ux FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git'
    set -Ux FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
    set -Ux FZF_ALT_C_COMMAND 'fd --type d --hidden --follow --exclude .git'
else
    set -Ux FZF_DEFAULT_COMMAND 'find . -path .git -prune -o -type f -print'
    set -Ux FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
    set -Ux FZF_ALT_C_COMMAND 'find . -path .git -prune -o -type d -print'
end
if type -q tree
    set -Ux FZF_CTRL_T_OPTS "--preview 'test -d {} && tree -C -L 2 {} || head -100 {}'"
    set -Ux FZF_ALT_C_OPTS "--preview 'tree -C -L 2 {}'"
else
    set -Ux FZF_CTRL_T_OPTS "--preview 'head -100 {}'"
    set -e FZF_ALT_C_OPTS
end

# ---- Sentinel: everything above is now persisted ------------------------
set -U __fish_universal_v v3
