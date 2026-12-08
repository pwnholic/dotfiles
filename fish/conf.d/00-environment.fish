# 00-environment.fish -- environment and PATH for EVERY fish process.
#
# Everything in here runs in every mode (interactive, login, `fish -c`,
# scripts) and always together, so it is one file with sections rather
# than several: environment.d import, PATH, editor/pager, per-app vars,
# fzf, ssh-agent, secrets path. Split a new file out of this one only
# when a part needs a different load condition or load order.
#
# ~/.config/environment.d is the single source of truth for tool
# locations. The systemd generator is used instead of a fish parser so
# quoting, escapes and ${VAR} expansion follow the exact semantics the
# user manager uses. Fish, systemd units and non-fish children then
# agree on every value.

set -l config_home $XDG_CONFIG_HOME
test -n "$config_home"; or set config_home $HOME/.config
set -l envdir $config_home/environment.d
set -l envfiles $envdir/*.conf

if test -e $envfiles[1]
    set -l generator
    for p in \
        /usr/lib/systemd/user-environment-generators/30-systemd-environment-d-generator \
        /lib/systemd/user-environment-generators/30-systemd-environment-d-generator
        if test -x $p
            set generator $p
            break
        end
    end
    if test -n "$generator"
        for line in (XDG_CONFIG_HOME=$config_home $generator 2>/dev/null)
            set -l kv (string split -m1 = -- $line)
            test (count $kv) -eq 2; or continue
            set -gx $kv[1] $kv[2]
        end
    end
end

# --- PATH -------------------------------------------------------------
# Built here, not in environment.d: a PATH= line there replaces the whole
# variable. One fish_add_path call, direct to PATH (-P) so no
# fish_user_paths universal variable is written. Missing dirs skipped.
# Add a tool: add its bin dir to the list below (order = priority).
set -l data_home (__fish_xdg data)
set -l local_bin $HOME/.local/bin

set -l cargo_bin $CARGO_HOME/bin
test -n "$CARGO_HOME"; or set cargo_bin $data_home/cargo/bin
set -l bun_bin $BUN_INSTALL_BIN
test -n "$BUN_INSTALL_BIN"; or set bun_bin $local_bin
set -l go_bin $GOBIN
test -n "$GOBIN"; or set go_bin $local_bin
set -l uv_bin $UV_TOOL_BIN_DIR
test -n "$UV_TOOL_BIN_DIR"; or set uv_bin $local_bin
set -l avm_bin $AVM_HOME/bin
test -n "$AVM_HOME"; or set avm_bin $data_home/avm/bin
set -l deno_bin $DENO_INSTALL_ROOT/bin
test -n "$DENO_INSTALL_ROOT"; or set deno_bin $data_home/deno/bin
set -l solana_bin $data_home/solana/active_release/bin

set -l dirs
for d in $local_bin $cargo_bin $bun_bin $go_bin $uv_bin $avm_bin \
    $solana_bin $deno_bin $HOME/.elan/bin $HOME/.config/.foundry/bin \
    $HOME/.opencode/bin \
    $HOME/.pdtm/go/bin

    test -n "$d"; and test -d $d; and set -a dirs $d
end
test (count $dirs) -gt 0; and fish_add_path -P -p $dirs

# A broken parent environment must never leave the shell without /usr/bin.
contains -- /usr/bin $PATH; or set -gx PATH /usr/bin $PATH

# --- Editor and pager ---------------------------------------------------
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx SUDO_EDITOR nvim
set -gx MANPAGER 'nvim +Man!'
set -gx MANWIDTH 999
set -gx LESS '-R -M -i -j4 --incsearch'
set -gx LESSHISTFILE -

# --- Per-app variables --------------------------------------------------
# Tool *locations* belong in environment.d; this is only values each app
# reads from its env.
set -gx DEEPTUTOR_HOME $HOME/Vault/deeptutor
set -gx OBSIDIAN_VAULT $HOME/Vault/obsidian
set -gx ZREAD_MODEL glm-5.3-flash
set -gx ZREAD_LANG en
set -gx ELECTRON_OZONE_PLATFORM_HINT auto

# --- fzf defaults -------------------------------------------------------
# Only the FZF_* variables; the interactive widget is in 20-tools.fish
# and can be disabled there without losing these settings.
# FZF_*_COMMAND runs when fzf starts, not at shell startup. fd is
# preferred; find is the always-present fallback.
set -gx FZF_DEFAULT_OPTS "\
--height=60% --layout=reverse --border=rounded --info=inline-right \
--prompt=' ' --pointer='>' --marker='*' \
--color=bg+:#141821,bg:#0d1017,spinner:#e6b450,hl:#39bae6 \
--color=fg:#bfbdb6,header:#5a6673,info:#e6b450,pointer:#e6b450 \
--color=marker:#aad94c,fg+:#bfbdb6,prompt:#e6b450,hl+:#39bae6 \
--color=border:#1b1f29,label:#bfbdb6,query:#bfbdb6"
if type -q fd
    set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git'
    set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
    set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --follow --exclude .git'
else
    set -gx FZF_DEFAULT_COMMAND 'find . -path .git -prune -o -type f -print'
    set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
    set -gx FZF_ALT_C_COMMAND 'find . -path .git -prune -o -type d -print'
end
if type -q tree
    set -gx FZF_CTRL_T_OPTS "--preview 'test -d {} && tree -C -L 2 {} || head -100 {}'"
    set -gx FZF_ALT_C_OPTS "--preview 'tree -C -L 2 {}'"
else
    set -gx FZF_CTRL_T_OPTS "--preview 'head -100 {}'"
    set -e FZF_ALT_C_OPTS
end

# --- ssh-agent fallback ---------------------------------------------------
if not set -q SSH_AUTH_SOCK; or not ssh-add -l >/dev/null 2>&1
    eval (ssh-agent -c) >/dev/null
end

# --- Secrets session file path ------------------------------------------
# Written by `secrets` (functions/secrets.fish, mode 600) and read at
# startup by 10-shell.fish. Prefer tmpfs ($XDG_RUNTIME_DIR, cleared at
# logout); fall back to the cache directory.
if test -n "$XDG_RUNTIME_DIR"
    set -g __fish_secrets_env $XDG_RUNTIME_DIR/fish-secrets.env
else
    set -g __fish_secrets_env (__fish_xdg cache)/fish/secrets.env
end
