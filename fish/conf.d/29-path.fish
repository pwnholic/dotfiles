function nvm_latest_bin
    set -l versions $HOME/.config/nvm/versions/node/v*

    if test (count $versions) -eq 0
        return 1
    end

    printf '%s\n' $versions | sort --version-sort | tail -n 1 | string join '' | string replace -r '$' '/bin'
end

fish_add_path --path --prepend \
    $HOME/.local/bin \
    $HOME/.local/share/solana/install/active_release/bin \
    $HOME/.local/share/cargo/bin \
    (nvm_latest_bin)
