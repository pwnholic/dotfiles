# Print an optspec for argparse to handle cmd's options that are independent of any subcommand.
function __fish_avm_global_optspecs
    string join \n h/help V/version
end

function __fish_avm_needs_command
    # Figure out if the current invocation already has a command.
    set -l cmd (commandline -opc)
    set -e cmd[1]
    argparse -s (__fish_avm_global_optspecs) -- $cmd 2>/dev/null
    or return
    if set -q argv[1]
        # Also print the command, so this can be used to figure out what it is.
        echo $argv[1]
        return 1
    end
    return 0
end

function __fish_avm_using_subcommand
    set -l cmd (__fish_avm_needs_command)
    test -z "$cmd"
    and return 1
    contains -- $cmd[1] $argv
end

complete -c avm -n "__fish_avm_needs_command" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_needs_command" -s V -l version -d 'Print version'
complete -c avm -n "__fish_avm_needs_command" -f -a "use" -d 'Use a specific version of Anchor'
complete -c avm -n "__fish_avm_needs_command" -f -a "install" -d 'Install a version of Anchor'
complete -c avm -n "__fish_avm_needs_command" -f -a "uninstall" -d 'Uninstall a version of Anchor'
complete -c avm -n "__fish_avm_needs_command" -f -a "list" -d 'List available versions of Anchor'
complete -c avm -n "__fish_avm_needs_command" -f -a "update" -d 'Update to the latest Anchor version'
complete -c avm -n "__fish_avm_needs_command" -f -a "self-update" -d 'Update avm itself to the latest version via cargo install'
complete -c avm -n "__fish_avm_needs_command" -f -a "nightly" -d 'Enable or disable the Anchor nightly channel'
complete -c avm -n "__fish_avm_needs_command" -f -a "completions" -d 'Generate shell completions for AVM'
complete -c avm -n "__fish_avm_needs_command" -f -a "solana" -d 'Resolve or install the Solana CLI for the current project'
complete -c avm -n "__fish_avm_needs_command" -f -a "platform-tools" -d 'Inspect or manage the Solana platform-tools toolchain'
complete -c avm -n "__fish_avm_needs_command" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c avm -n "__fish_avm_using_subcommand use" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand install" -l path -d 'Path to local anchor repo, conflicts with `version_or_commit`' -r
complete -c avm -n "__fish_avm_using_subcommand install" -l force -d 'Flag to force installation even if the version is already installed'
complete -c avm -n "__fish_avm_using_subcommand install" -l from-source -d 'Build from source code rather than downloading prebuilt binaries'
complete -c avm -n "__fish_avm_using_subcommand install" -l skip-attestation -d 'Skip build provenance attestation verification. This is potentially dangerous because downloaded binaries will not be authenticated'
complete -c avm -n "__fish_avm_using_subcommand install" -l verify -d 'Install `solana-verify` as well'
complete -c avm -n "__fish_avm_using_subcommand install" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand uninstall" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand list" -l pre-release -d 'Include pre-release versions in the list'
complete -c avm -n "__fish_avm_using_subcommand list" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand update" -l pre-release -d 'Include pre-release versions when selecting the latest'
complete -c avm -n "__fish_avm_using_subcommand update" -l skip-attestation -d 'Skip build provenance attestation verification. This is potentially dangerous because downloaded binaries will not be authenticated'
complete -c avm -n "__fish_avm_using_subcommand update" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand self-update" -l pre-release -d 'Update to the latest pre-release version instead of the latest stable'
complete -c avm -n "__fish_avm_using_subcommand self-update" -l bleeding-edge -d 'Build and install from the latest commit on the master branch'
complete -c avm -n "__fish_avm_using_subcommand self-update" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand nightly" -l disable -d 'Disable the nightly channel and restore normal version resolution'
complete -c avm -n "__fish_avm_using_subcommand nightly" -l skip-attestation -d 'Skip build provenance attestation verification. This is potentially dangerous because downloaded binaries will not be authenticated'
complete -c avm -n "__fish_avm_using_subcommand nightly" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand completions" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand solana; and not __fish_seen_subcommand_from resolve install help" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand solana; and not __fish_seen_subcommand_from resolve install help" -f -a "resolve" -d 'Resolve which Solana CLI version this project should use'
complete -c avm -n "__fish_avm_using_subcommand solana; and not __fish_seen_subcommand_from resolve install help" -f -a "install" -d 'Install and activate a Solana CLI version. With no argument, installs the project-resolved version'
complete -c avm -n "__fish_avm_using_subcommand solana; and not __fish_seen_subcommand_from resolve install help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c avm -n "__fish_avm_using_subcommand solana; and __fish_seen_subcommand_from resolve" -s h -l help -d 'Print help (see more with \'--help\')'
complete -c avm -n "__fish_avm_using_subcommand solana; and __fish_seen_subcommand_from install" -l force -d 'Run the installer even if the requested version is already active'
complete -c avm -n "__fish_avm_using_subcommand solana; and __fish_seen_subcommand_from install" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand solana; and __fish_seen_subcommand_from help" -f -a "resolve" -d 'Resolve which Solana CLI version this project should use'
complete -c avm -n "__fish_avm_using_subcommand solana; and __fish_seen_subcommand_from help" -f -a "install" -d 'Install and activate a Solana CLI version. With no argument, installs the project-resolved version'
complete -c avm -n "__fish_avm_using_subcommand solana; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and not __fish_seen_subcommand_from resolve install list uninstall help" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and not __fish_seen_subcommand_from resolve install list uninstall help" -f -a "resolve" -d 'Resolve which platform-tools version this project should use'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and not __fish_seen_subcommand_from resolve install list uninstall help" -f -a "install" -d 'Install a platform-tools version. With no argument, installs the project-resolved version'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and not __fish_seen_subcommand_from resolve install list uninstall help" -f -a "list" -d 'List installed platform-tools versions under `$AVM_HOME/platform-tools`'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and not __fish_seen_subcommand_from resolve install list uninstall help" -f -a "uninstall" -d 'Remove an installed platform-tools version'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and not __fish_seen_subcommand_from resolve install list uninstall help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from resolve" -l solana-version -d 'Resolve platform-tools for this Solana CLI version instead of the project' -r
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from resolve" -l anchor-version -d 'Map this Anchor CLI version to Solana before resolving platform-tools' -r
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from resolve" -l output -d 'Select whether to print diagnostics or only the platform-tools version' -r -f -a "human\t''
version\t''"
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from resolve" -s h -l help -d 'Print help (see more with \'--help\')'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from install" -l force -d 'Re-download and replace an existing install'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from install" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from list" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from uninstall" -s h -l help -d 'Print help'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from help" -f -a "resolve" -d 'Resolve which platform-tools version this project should use'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from help" -f -a "install" -d 'Install a platform-tools version. With no argument, installs the project-resolved version'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from help" -f -a "list" -d 'List installed platform-tools versions under `$AVM_HOME/platform-tools`'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from help" -f -a "uninstall" -d 'Remove an installed platform-tools version'
complete -c avm -n "__fish_avm_using_subcommand platform-tools; and __fish_seen_subcommand_from help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "use" -d 'Use a specific version of Anchor'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "install" -d 'Install a version of Anchor'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "uninstall" -d 'Uninstall a version of Anchor'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "list" -d 'List available versions of Anchor'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "update" -d 'Update to the latest Anchor version'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "self-update" -d 'Update avm itself to the latest version via cargo install'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "nightly" -d 'Enable or disable the Anchor nightly channel'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "completions" -d 'Generate shell completions for AVM'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "solana" -d 'Resolve or install the Solana CLI for the current project'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "platform-tools" -d 'Inspect or manage the Solana platform-tools toolchain'
complete -c avm -n "__fish_avm_using_subcommand help; and not __fish_seen_subcommand_from use install uninstall list update self-update nightly completions solana platform-tools help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c avm -n "__fish_avm_using_subcommand help; and __fish_seen_subcommand_from solana" -f -a "resolve" -d 'Resolve which Solana CLI version this project should use'
complete -c avm -n "__fish_avm_using_subcommand help; and __fish_seen_subcommand_from solana" -f -a "install" -d 'Install and activate a Solana CLI version. With no argument, installs the project-resolved version'
complete -c avm -n "__fish_avm_using_subcommand help; and __fish_seen_subcommand_from platform-tools" -f -a "resolve" -d 'Resolve which platform-tools version this project should use'
complete -c avm -n "__fish_avm_using_subcommand help; and __fish_seen_subcommand_from platform-tools" -f -a "install" -d 'Install a platform-tools version. With no argument, installs the project-resolved version'
complete -c avm -n "__fish_avm_using_subcommand help; and __fish_seen_subcommand_from platform-tools" -f -a "list" -d 'List installed platform-tools versions under `$AVM_HOME/platform-tools`'
complete -c avm -n "__fish_avm_using_subcommand help; and __fish_seen_subcommand_from platform-tools" -f -a "uninstall" -d 'Remove an installed platform-tools version'
