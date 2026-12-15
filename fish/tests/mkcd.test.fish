source (status dirname)/_harness.fish
_test_begin mkcd
source (status dirname)/../functions/mkcd.fish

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

_test_end
