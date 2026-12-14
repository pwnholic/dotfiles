# Minimal assertions; no external test framework (fishtape/littlecheck).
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
