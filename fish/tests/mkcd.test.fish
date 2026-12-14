# Run with: fish --no-config tests/mkcd.test.fish
set -g _test_failures 0
source (status dirname)/_assert.fish
source (status dirname)/../functions/mkcd.fish

set -l old_pwd $PWD
set -g _test_tmp (mktemp -d)
or exit 1
function _cleanup --on-event fish_exit
    command rm -rf -- $_test_tmp
end

mkcd $_test_tmp/a/b
_assert_status 'mkcd creates nested directories' $status 0
_assert_eq 'mkcd enters the directory' "$PWD" "$_test_tmp/a/b"

mkcd $_test_tmp/a/b
_assert_status 'mkcd re-enters an existing directory' $status 0

mkcd "$_test_tmp/space dir"
_assert_status 'mkcd handles spaces' $status 0
_assert_eq 'mkcd enters a path with spaces' "$PWD" "$_test_tmp/space dir"

set -l before $PWD
mkcd
_assert_status 'mkcd requires one argument' $status 2
_assert_eq 'mkcd does not move without an argument' "$PWD" "$before"

cd $old_pwd

if test $_test_failures -eq 0
    echo 'ok: mkcd'
    exit 0
end
echo "failures: $_test_failures" >&2
exit 1
