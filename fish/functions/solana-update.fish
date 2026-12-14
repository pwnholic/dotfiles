function solana-update --description 'Update Agave CLI, AVM, and Surfpool'
    command -q agave-install; or begin
        echo 'solana-update: agave-install not found' >&2
        return 1
    end
    echo '==> agave-install update'
    agave-install update; or return

    command -q avm; or begin
        echo 'solana-update: avm not found' >&2
        return 1
    end
    echo '==> avm self-update'
    avm self-update; or return

    command -q surfpool; or begin
        echo 'solana-update: surfpool not found' >&2
        return 1
    end
    echo '==> surfpool update'
    surfpool update
end
