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

    command -q solana; and solana --version
    command -q avm; and avm --version
    command -q surfpool; and surfpool --version

    # Read AVM state instead of `anchor --version`: the latter installs and
    # switches toolchains, which a doctor command must not do.
    if set -q AVM_HOME; and test -r $AVM_HOME/.version
        printf '%-14s %s (active)\n' anchor (string collect < $AVM_HOME/.version)
    else
        printf '%-14s not initialized; run anchor-use VERSION\n' anchor >&2
        set missing 1
    end
    return $missing
end
