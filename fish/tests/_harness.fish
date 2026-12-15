# Shared test support. Every test starts with:
#   source (status dirname)/_harness.fish
#   _test_begin NAME
# and ends with `_test_end`.
function _test_begin --description 'Start an isolated test: _test_begin NAME'
    set -g _test_failures 0
    set -g _test_name $argv[1]
    set -g _test_tmp (mktemp -d)
    or exit 1
    set -g _test_old_path $PATH
    set -g _test_old_pwd $PWD
    function _test_cleanup --on-event fish_exit
        command rm -rf -- $_test_tmp
    end
end

function _test_end --description 'Finish a test and print the summary line'
    cd $_test_old_pwd
    set -gx PATH $_test_old_path
    if test $_test_failures -eq 0
        echo "ok: $_test_name"
        exit 0
    end
    echo "failures: $_test_failures" >&2
    exit 1
end

function _assert_eq --description 'Assert ACTUAL equals EXPECTED: _assert_eq LABEL ACTUAL EXPECTED'
    if test "$argv[2]" = "$argv[3]"
        return 0
    end
    echo "FAIL $argv[1]: expected '$argv[3]', got '$argv[2]'" >&2
    set -g _test_failures (math $_test_failures + 1)
end

function _assert_status --description 'Assert ACTUAL status equals EXPECTED: _assert_status LABEL ACTUAL EXPECTED'
    if test $argv[2] -eq $argv[3]
        return 0
    end
    echo "FAIL $argv[1]: expected status $argv[3], got $argv[2]" >&2
    set -g _test_failures (math $_test_failures + 1)
end

function _stub --description 'Create an executable stub in a temp bin dir: _stub NAME SCRIPT'
    mkdir -p $_test_tmp/bin
    set -l target $_test_tmp/bin/$argv[1]
    printf '#!/bin/sh\n%s\n' $argv[2] >$target
    chmod +x $target
end
