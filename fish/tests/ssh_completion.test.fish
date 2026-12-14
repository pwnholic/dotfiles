# Run with: fish --no-config tests/ssh_completion.test.fish
set -g _test_failures 0
source (status dirname)/_assert.fish
source (status dirname)/../functions/__complete_ssh.fish
source (status dirname)/../functions/__complete_ssh_servers.fish
source (status dirname)/../functions/__complete_ssh_paths.fish

set -l tmp (mktemp -d)
or exit 1
function _cleanup --on-event fish_exit
    command rm -rf -- $tmp
end

set -l known_hosts $tmp/known_hosts
printf '%s\n' \
    'github.com ssh-ed25519 AAAA' \
    'gitlab.com,alt ssh-ed25519 AAAA' \
    '|1|hashed ssh-ed25519 AAAA' >$known_hosts

set -l out (__complete_ssh_servers 'me@git' $known_hosts)
_assert_eq 'known_hosts prefix' (string join ' ' $out) 'me@alt: me@github.com: me@gitlab.com:'

set -l out (__complete_ssh_servers 'me@' $known_hosts)
string match -q '*|1|*' -- $out
_assert_status 'hashed host is skipped' $status 1

set -l bin $tmp/bin
mkdir -p $bin
printf '%s\n' '#!/bin/sh' 'printf "%s\n" "$@" > "$STUB_LOG"' 'printf "docs/\nDownloads/\n"' >$bin/ssh
chmod +x $bin/ssh
set -l old_path $PATH
set -l log $tmp/ssh.log
set -gx PATH $bin $old_path
set -gx STUB_LOG $log

set -l out (__complete_ssh_paths 'me@host:doc')
_assert_eq 'path completion prefix' (string join ' ' $out) 'me@host:docs/ me@host:Downloads/'
grep -q 'BatchMode=yes' $log
_assert_status 'ssh uses BatchMode' $status 0
grep -q 'ConnectTimeout=1' $log
_assert_status 'ssh uses ConnectTimeout' $status 0
grep -qF "ls -Adp -- '*doc*'" $log
_assert_status 'remote ls is quoted' $status 0

set -gx PATH $old_path
set -e STUB_LOG

if test $_test_failures -eq 0
    echo 'ok: ssh completion'
    exit 0
end
echo "failures: $_test_failures" >&2
exit 1
