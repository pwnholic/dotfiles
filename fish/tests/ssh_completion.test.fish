source (status dirname)/_harness.fish
_test_begin ssh_completion
source (status dirname)/../functions/__complete_ssh.fish
source (status dirname)/../functions/__complete_ssh_servers.fish
source (status dirname)/../functions/__complete_ssh_paths.fish

set -l known_hosts $_test_tmp/known_hosts
printf '%s\n' \
    'github.com ssh-ed25519 AAAA' \
    'gitlab.com,alt ssh-ed25519 AAAA' \
    '|1|hashed ssh-ed25519 AAAA' >$known_hosts

set -l out (__complete_ssh_servers 'me@git' $known_hosts)
_assert_eq 'known_hosts prefix' (string join ' ' $out) 'me@alt: me@github.com: me@gitlab.com:'

set -l out (__complete_ssh_servers 'me@' $known_hosts)
string match -q '*|1|*' -- $out
_assert_status 'hashed host is skipped' $status 1

_stub ssh 'printf "%s\n" "$@" > "$STUB_LOG"; printf "docs/\nDownloads/\n"'
set -l log $_test_tmp/ssh.log
set -gx PATH $_test_tmp/bin $_test_old_path
set -gx STUB_LOG $log

set -l out (__complete_ssh_paths 'me@host:doc')
_assert_eq 'path completion prefix' (string join ' ' $out) 'me@host:docs/ me@host:Downloads/'
grep -q 'BatchMode=yes' $log
_assert_status 'ssh uses BatchMode' $status 0
grep -q 'ConnectTimeout=1' $log
_assert_status 'ssh uses ConnectTimeout' $status 0
grep -qF "ls -Adp -- '*doc*'" $log
_assert_status 'remote ls is quoted' $status 0
set -e STUB_LOG

_test_end
