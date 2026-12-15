source (status dirname)/_harness.fish
_test_begin autols
source (status dirname)/../functions/__autols.fish

_stub eza 'printf "EZA\n"'
set -gx PATH $_test_tmp/bin $_test_old_path

__autols >$_test_tmp/out
_assert_status 'autols exits successfully' $status 0
_assert_eq 'autols runs eza' (string collect <$_test_tmp/out) EZA

set -l out (__autols)
_assert_eq 'autols skips command substitution' "$out" ''

set -gx PATH /nonexistent
__autols >$_test_tmp/out
_assert_status 'autols skips missing eza' $status 0
_assert_eq 'autols emits nothing without eza' (string collect <$_test_tmp/out) ''

source (status dirname)/../conf.d/51-autols.fish
functions -q __autols_on_pwd
_assert_status 'autols event is interactive-only' $status 1

_test_end
