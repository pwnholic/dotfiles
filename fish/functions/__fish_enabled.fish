# __fish_enabled -- is an optional module turned on?
#
# Usage:  __fish_enabled <name>
#   e.g.  __fish_enabled atuin; or return
#
# Convention: a module is disabled when the universal variable
# fish_no_<name> is 1, true, yes or on. Everything else (unset, 0, or any
# other value) means enabled.
#
#   set -U fish_no_atuin 1     # disable atuin from the next shell on
#   set -U -e fish_no_atuin    # re-enable it
#
# `fish-config status` lists every module disabled this way.
#
# Errors handled:
#   - unknown name             -> enabled (opt-out config cannot break boot)
#   - no argument              -> enabled

function __fish_enabled --description 'Check a fish_no_<name> toggle (0 = enabled)'
    test (count $argv) -ge 1; or return 0
    set -l var fish_no_$argv[1]
    if set -q $var
        switch "$$var"
            case 1 true yes on
                return 1
        end
    end
    return 0
end
