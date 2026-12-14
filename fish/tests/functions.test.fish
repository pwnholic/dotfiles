# Run with: fish --no-config tests/functions.test.fish
set -g _test_failures 0
source (status dirname)/_assert.fish
source (status dirname)/../functions/nvm.fish
source (status dirname)/../functions/with-secret.fish
source (status dirname)/../functions/clear.fish
source (status dirname)/../functions/anchor-use.fish

set -l old_path $PATH
set -g _test_tmp (mktemp -d)
or exit 1
function _cleanup --on-event fish_exit
    command rm -rf -- $_test_tmp
end

# --- with-secret ---
mkdir -p $_test_tmp/ok $_test_tmp/empty $_test_tmp/fail
printf '#!/bin/sh\nprintf s3cr3t\n' >$_test_tmp/ok/gopass
printf '#!/bin/sh\nexit 0\n' >$_test_tmp/empty/gopass
printf '#!/bin/sh\nexit 3\n' >$_test_tmp/fail/gopass
chmod +x $_test_tmp/ok/gopass $_test_tmp/empty/gopass $_test_tmp/fail/gopass

set -e _TEST_SECRET
set -gx PATH $_test_tmp/ok $old_path
with-secret _TEST_SECRET entry sh -c 'test "$_TEST_SECRET" = s3cr3t'
_assert_status 'with-secret exports the secret' $status 0
set -q _TEST_SECRET
_assert_status 'with-secret does not leak the variable' $status 1

set -gx PATH $_test_tmp/empty $old_path
with-secret _TEST_SECRET entry true
_assert_status 'with-secret rejects an empty secret' $status 1

set -gx PATH $_test_tmp/fail $old_path
with-secret _TEST_SECRET entry true
_assert_status 'with-secret propagates gopass failure' $status 3

with-secret _TEST_SECRET
_assert_status 'with-secret requires three arguments' $status 2

# --- nvm: guard fails fast when bash is unavailable ---
set -gx PATH /nonexistent
nvm --version
_assert_status 'nvm fails without bash' $status 1
set -gx PATH $old_path

# --- clear / anchor ---
set -l clear_out (clear)
test -n "$clear_out"
_assert_status 'clear emits escape sequences' $status 0

anchor-use
_assert_status 'anchor-use requires an argument' $status 2

if test $_test_failures -eq 0
    echo 'ok: functions'
    exit 0
end
echo "failures: $_test_failures" >&2
exit 1
