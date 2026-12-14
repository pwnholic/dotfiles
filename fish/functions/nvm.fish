# nvm ships a bash-only init script (/usr/share/nvm/init-nvm.sh); fish cannot
# source it. Run nvm inside bash and copy back the environment it changes
# (PATH, NVM_*), so `nvm use` affects the calling fish shell.
# Removed when nvm gains a native fish entry point.
function nvm --description 'Run nvm (bash-only) and import its environment'
    set -l init /usr/share/nvm/init-nvm.sh
    command -q bash
    or begin
        echo 'nvm: bash is not installed' >&2
        return 1
    end
    test -f $init
    or begin
        echo "nvm: $init not found (install nvm)" >&2
        return 1
    end

    set -l tmp (mktemp)
    or return 1
    set -l st 1
    bash --noprofile --norc -c '
        init=$1
        tmp=$2
        shift 2
        if ! . "$init" >/dev/null 2>&1; then
            echo "nvm: cannot source $init" >&2
            exit 1
        fi
        nvm "$@"
        st=$?
        env > "$tmp"
        exit $st
    ' _ $init $tmp $argv
    set st $status

    # Copy back only the variables nvm manages.
    if test -s $tmp
        while read -l line
            set -l parts (string split -m1 = -- $line)
            test (count $parts) -eq 2
            or continue
            switch $parts[1]
                case PATH MANPATH NVM_DIR NVM_BIN NVM_INC NVM_CD_FLAGS NVM_RC_VERSION NODE_PATH
                    test -n "$parts[2]"
                    and set -gx $parts[1] "$parts[2]"
            end
        end <$tmp
    end
    command rm -f -- $tmp
    return $st
end
