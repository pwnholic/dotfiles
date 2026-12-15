function __nvm_latest_bin --description 'Print the newest installed nvm node bin directory'
    set -l nvm_home $NVM_DIR
    set -q nvm_home[1]; or set nvm_home $HOME/.config/nvm

    set -l versions $nvm_home/versions/node/v*
    if test (count $versions) -eq 0
        return 1
    end

    printf '%s\n' $versions | sort --version-sort | tail -n 1 | string join '' | string replace -r '$' /bin
end
