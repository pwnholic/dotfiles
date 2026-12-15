source (status dirname)/_harness.fish
_test_begin uv_venv
source (status dirname)/../functions/__uv_venv.fish
source (status dirname)/../functions/__uv_venv_activate.fish
source (status dirname)/../functions/__uv_venv_deactivate.fish
source (status dirname)/../functions/__uv_venv_remove_path.fish
source (status dirname)/../conf.d/50-uv.fish
functions -q __uv_venv_on_pwd
_assert_status 'uv event is interactive-only' $status 1

_stub uv 'mkdir -p "$2/bin"; printf "#!/bin/sh\n" >"$2/bin/python"; chmod +x "$2/bin/python"'
set -gx PATH $_test_tmp/bin $_test_old_path
set -e VIRTUAL_ENV
set -e __UV_VENV_ACTIVE

mkdir -p $_test_tmp/proj/.venv/bin $_test_tmp/proj/sub
printf '#!/bin/sh\n' >$_test_tmp/proj/.venv/bin/python
chmod +x $_test_tmp/proj/.venv/bin/python
cd $_test_tmp/proj/sub
__uv_venv
_assert_eq 'activates the parent venv' "$VIRTUAL_ENV" "$_test_tmp/proj/.venv"
_assert_eq 'prepends the venv bin' "$PATH[1]" "$_test_tmp/proj/.venv/bin"

__uv_venv
_assert_eq 'does not duplicate the venv bin' (count (string match -e -- "$VIRTUAL_ENV/bin" $PATH)) 1

mkdir -p $_test_tmp/empty
cd $_test_tmp/empty
__uv_venv
set -q VIRTUAL_ENV
_assert_status 'deactivates when leaving' $status 1
set -q __UV_VENV_ACTIVE
_assert_status 'clears the active marker' $status 1

set -gx VIRTUAL_ENV /manual/venv
cd $_test_tmp/proj/sub
__uv_venv
_assert_eq 'keeps a manual venv' "$VIRTUAL_ENV" /manual/venv
set -q __UV_VENV_ACTIVE
_assert_status 'does not claim a manual venv' $status 1
set -e VIRTUAL_ENV

__uv_venv
set -gx VIRTUAL_ENV /manual/venv
cd $_test_tmp/empty
__uv_venv
_assert_eq 'keeps a manual switch' "$VIRTUAL_ENV" /manual/venv
set -q __UV_VENV_ACTIVE
_assert_status 'releases the old marker' $status 1
contains -- "$_test_tmp/proj/.venv/bin" $PATH
_assert_status 'removes the old venv bin' $status 1
set -e VIRTUAL_ENV

mkdir -p $_test_tmp/newproj
touch $_test_tmp/newproj/uv.lock
cd $_test_tmp/newproj
__uv_venv
_assert_eq 'creates a venv from uv.lock' "$VIRTUAL_ENV" "$_test_tmp/newproj/.venv"
test -x $_test_tmp/newproj/.venv/bin/python
_assert_status 'creates a usable python' $status 0

mkdir -p $_test_tmp/no-create
touch $_test_tmp/no-create/uv.lock
cd $_test_tmp/no-create
__uv_venv --no-create
set -q VIRTUAL_ENV
_assert_status 'no-create does not activate' $status 1
test -e $_test_tmp/no-create/.venv
_assert_status 'no-create does not create' $status 1

mkdir -p $_test_tmp/pyproj
touch $_test_tmp/pyproj/pyproject.toml
cd $_test_tmp/pyproj
__uv_venv
test -e $_test_tmp/pyproj/.venv
_assert_status 'does not create from pyproject.toml alone' $status 1

mkdir -p $_test_tmp/no-uv
touch $_test_tmp/no-uv/uv.lock
cd $_test_tmp/no-uv
set -gx PATH /nonexistent
__uv_venv
_assert_status 'missing uv exits successfully' $status 0
test -e $_test_tmp/no-uv/.venv
_assert_status 'missing uv does not create' $status 1

cd $_test_tmp
set -e VIRTUAL_ENV
set -e __UV_VENV_ACTIVE

_test_end
