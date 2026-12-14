# Run with: fish --no-config tests/autols.test.fish
set -g _test_failures 0
source (status dirname)/_assert.fish
source (status dirname)/../functions/__autols.fish

set -l old_path $PATH
set -g _test_tmp (mktemp -d)
or exit 1
function _cleanup --on-event fish_exit
    command rm -rf -- $_test_tmp
end

mkdir -p $_test_tmp/bin
printf '#!/bin/sh\nprintf "EZA\\n"\n' >$_test_tmp/bin/eza
chmod +x $_test_tmp/bin/eza
set -gx PATH $_test_tmp/bin $old_path

__autols >$_test_tmp/out
_assert_status 'autols exits successfully' $status 0
_assert_eq 'autols runs eza' (string collect <$_test_tmp/out) EZA

set -l out (__autols)
_assert_eq 'autols skips command substitution' "$out" ''

set -gx PATH /nonexistent
__autols >$_test_tmp/out
_assert_status 'autols skips missing eza' $status 0
_assert_eq 'autols emits nothing without eza' (string collect <$_test_tmp/out) ''
set -gx PATH $_test_tmp/bin $old_path

source (status dirname)/../conf.d/26-autols.fish
functions -q __autols_on_pwd
_assert_status 'autols event is interactive-only' $status 1

if test $_test_failures -eq 0
    echo 'ok: autols'
    exit 0
end
echo "failures: $_test_failures" >&2
exit 1
