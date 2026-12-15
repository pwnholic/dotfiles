source (status dirname)/_harness.fish
_test_begin functions
source (status dirname)/../functions/with-secret.fish
source (status dirname)/../functions/clear.fish
source (status dirname)/../functions/anchor-use.fish

# --- with-secret: single binding ---
_stub gopass 'printf s3cr3t'
set -gx PATH $_test_tmp/bin $_test_old_path
set -e _TEST_SECRET
with-secret _TEST_SECRET=entry -- sh -c 'test "$_TEST_SECRET" = s3cr3t'
_assert_status 'with-secret exports the secret' $status 0
set -q _TEST_SECRET
_assert_status 'with-secret does not leak the variable' $status 1

# --- with-secret: multiple bindings ---
_stub gopass 'printf "%s\n" "$*" > "$STUB_LOG"; case "$*" in *one*) printf one;; *two*) printf two;; esac'
set -gx STUB_LOG $_test_tmp/gopass.log
with-secret A=one B=two -- sh -c 'test "$A" = one && test "$B" = two'
_assert_status 'with-secret exports every binding' $status 0
set -q A; or set -q B
_assert_status 'with-secret leaves no bindings behind' $status 1
set -e STUB_LOG

# --- with-secret: boundary failures ---
_stub gopass 'exit 0'
with-secret A=entry -- true
_assert_status 'with-secret rejects an empty secret' $status 1
_stub gopass 'exit 3'
with-secret A=entry -- true
_assert_status 'with-secret propagates gopass failure' $status 3
with-secret A=entry true
_assert_status 'with-secret requires --' $status 2
with-secret 9BAD=entry -- true
_assert_status 'with-secret validates variable names' $status 2
with-secret A= -- true
_assert_status 'with-secret rejects empty entries' $status 2
set -gx PATH /nonexistent
with-secret A=entry -- true
_assert_status 'with-secret reports missing gopass' $status 1

# --- clear / anchor ---
set -gx PATH $_test_tmp/bin $_test_old_path
set -l clear_out (clear)
test -n "$clear_out"
_assert_status 'clear emits escape sequences' $status 0

anchor-use
_assert_status 'anchor-use requires an argument' $status 2

_test_end
