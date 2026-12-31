function solana-doctor --description 'Show Solana toolchain paths and versions (read-only)'
    set -l missing 0
    for tool in solana agave-install avm anchor surfpool
        if command -q $tool
            printf '%-14s %s\n' $tool (command -v $tool)
        else
            printf '%-14s missing from PATH\n' $tool >&2
            set missing 1
        end
    end

    command -q solana; and command solana --version
    command -q avm; and command avm --version
    command -q surfpool; and command surfpool --version

    # Read AVM state instead of `anchor --version`: the latter installs and
    # switches toolchains, which a doctor command must not do.
    set -l avm_home $AVM_HOME
    set -q avm_home[1]; or set avm_home $XDG_DATA_HOME/avm
    if test -r $avm_home/.version
        printf '%-14s %s (active)\n' anchor (string collect <$avm_home/.version)
    else
        printf '%-14s not initialized; run anchor-use VERSION\n' anchor >&2
        set missing 1
    end
    return $missing
end
