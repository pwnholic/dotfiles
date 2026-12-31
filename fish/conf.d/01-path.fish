# PATH for the fish shell. Static tool homes come from environment.d; fish
# owns PATH because nvm resolves its newest node directory at startup.
set -l data_home $XDG_DATA_HOME
set -q data_home[1]; or set data_home $HOME/.local/share

set -l elan_home $ELAN_HOME
set -q elan_home[1]; or set elan_home $data_home/elan

fish_add_path --path --prepend \
    $HOME/.local/bin \
    $data_home/solana/install/active_release/bin \
    $data_home/cargo/bin \
    $data_home/nvim/mason/bin \
    $elan_home/bin \
    (__nvm_latest_bin)
