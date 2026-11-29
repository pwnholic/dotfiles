# 30-abbr.fish — abbreviations. Interactive only.
#
# fish ≥ 4.9 defaults every abbreviation to `--position command`: it only
# expands when typed as the command word, so `git ps` stays `git ps` (never
# `git pacman -Ss`) and `echo cat` stays `cat`. That is exactly the behaviour
# we want, so no flag is passed — `abbr --show` would not display it anyway.
# (`--position` after `--` would even be swallowed into the expansion, which
# is what broke `-`, `...` and `....` in an earlier version of this file.)
#
# Abbreviations are persisted by fish; re-adding on every shell is
# idempotent (overwrites, never errors) and keeps this file as the single
# source of truth.
#
# Errors handled:
#   - `abbr --function` needs fish ≥ 3.6 → version-checked; older fish gets
#     the static `vg` form and no `rgv`.
#   - expansion function missing (autoload failed) → abbr stays, expands to
#     nothing harmful (fish prints the trigger unchanged).
#
# BEHAVIOR NOTES: some of these override real commands in the interactive
# shell (cat, ls, ps, df, du, free, grep, fc). Use `command ps` or
# `builtin fc` for the original.

if not status is-interactive
    return
end

function __cmd_abbr --description 'Add an abbreviation (command position)'
    abbr --add $argv[1] $argv[2..-1]
end

# ── Neovim ────────────────────────────────────────────────────────────
__cmd_abbr v nvim
__cmd_abbr vi nvim
__cmd_abbr vim nvim
__cmd_abbr n 'nvim .'
__cmd_abbr vdiff 'nvim -d'
__cmd_abbr vc 'nvim ~/.config/nvim'
__cmd_abbr fc 'nvim ~/.config/fish'
__cmd_abbr kc 'nvim ~/.config/kitty/kitty.conf'
__cmd_abbr zc 'nvim ~/.config/zed/settings.json'
__cmd_abbr nc 'nvim ~/.config/noctalia'
__cmd_abbr uc 'nvim ~/.config/umbriel/config.toml'

# ── Files / search ────────────────────────────────────────────────────
__cmd_abbr ls 'ls --color=auto --group-directories-first'
__cmd_abbr ll 'ls -lah --color=auto --group-directories-first'
__cmd_abbr la 'ls -A --color=auto'
__cmd_abbr lt 'tree -L 2 --dirsfirst'
__cmd_abbr grep 'grep --color=auto'
__cmd_abbr rg 'rg --smart-case'
__cmd_abbr f 'fd --hidden --follow --exclude .git'
__cmd_abbr vf 'nvim (fzf)'

# ── Git ───────────────────────────────────────────────────────────────
__cmd_abbr g git
__cmd_abbr gs 'git status -sb'
__cmd_abbr ga 'git add'
__cmd_abbr gaa 'git add -A'
__cmd_abbr gc 'git commit'
__cmd_abbr gcm 'git commit -m'
__cmd_abbr gca 'git commit --amend'
__cmd_abbr gco 'git checkout'
__cmd_abbr gsw 'git switch'
__cmd_abbr gb 'git branch -vv'
__cmd_abbr gd 'git diff'
__cmd_abbr gds 'git diff --staged'
__cmd_abbr gl 'git log --oneline --graph --decorate -20'
__cmd_abbr gp 'git push'
__cmd_abbr gpf 'git push --force-with-lease'
__cmd_abbr gpl 'git pull --rebase --autostash'
__cmd_abbr gst 'git stash'
__cmd_abbr gstp 'git stash pop'
__cmd_abbr grb 'git rebase'
__cmd_abbr grbi 'git rebase -i'
__cmd_abbr gcl 'git clone'
__cmd_abbr gw 'git worktree'

# ── GitHub CLI ─────────────────────────────────────────────────────────
__cmd_abbr ghpr 'gh pr list'
__cmd_abbr ghprs 'gh pr status'
__cmd_abbr ghprc 'gh pr checkout'
__cmd_abbr ghd 'gh dash'

# ── System ────────────────────────────────────────────────────────────
__cmd_abbr cat 'cat -n'
__cmd_abbr df 'df -h'
__cmd_abbr du 'du -h --max-depth=1'
__cmd_abbr free 'free -h'
__cmd_abbr p pacman
__cmd_abbr ps 'pacman -Ss'
__cmd_abbr pq 'pacman -Qs'
__cmd_abbr pu 'sudo pacman -Syu'
__cmd_abbr sc systemctl
__cmd_abbr scu 'systemctl --user'
__cmd_abbr jc 'journalctl -xe'
__cmd_abbr jcu 'journalctl --user -xe'
__cmd_abbr bt btop
__cmd_abbr nmsg 'noctalia msg'
__cmd_abbr ports 'ss -tulpn'

# ── Rust / Bun ─────────────────────────────────────────────────────────
__cmd_abbr cb 'cargo build'
__cmd_abbr cbr 'cargo build --release'
__cmd_abbr cr 'cargo run'
__cmd_abbr ct 'cargo test'
__cmd_abbr ccl 'cargo clippy -- -D warnings'
__cmd_abbr cf 'cargo fmt'
__cmd_abbr bb 'bun run build'
__cmd_abbr bd 'bun dev'
__cmd_abbr btst 'bun test'

# ── Navigation ────────────────────────────────────────────────────────
# Triggers starting with `-` need `--` so abbr does not read them as flags.
abbr --add -- - 'cd -'
abbr --add -- ... 'cd ../..'
abbr --add -- .... 'cd ../../..'
__cmd_abbr dl 'cd ~/Downloads'
__cmd_abbr cfg 'cd ~/.config'
__cmd_abbr pj 'cd ~/Vault'

# ── Expansions that need computation (fish ≥ 3.6) ─────────────────────
# The expansion functions live in functions/__abbr_*.fish (autoloaded, so
# they cost nothing until used). `vg`: files changed since last commit.
# `rgv`: rg results into the nvim quickfix.
if string match -qr '^([3-9]\.[6-9]|[1-9][0-9]+\.)' -- $FISH_VERSION
    abbr --add vg --function __abbr_vg
    abbr --add rgv --function __abbr_rgv
else
    __cmd_abbr vg 'nvim (git diff --name-only HEAD 2>/dev/null)'
end

functions --erase __cmd_abbr
