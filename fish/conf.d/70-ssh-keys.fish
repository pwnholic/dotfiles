# Load the GitHub key into ssh-agent once per session. SSH_AUTH_SOCK is owned
# by environment.d/12-security.conf; this file only adds the identity.
if not status is-interactive
    return 0
end

set -q SSH_AUTH_SOCK; or return 0
test -f ~/.ssh/id_ed25519_github; or return 0

ssh-add -l >/dev/null 2>&1

switch $status
    case 0
        # Agent has identities; skip the passphrase prompt when ours is there.
        ssh-add -l | string match -q '*wigtono41@gmail.com*'; and return 0
        ssh-add -q ~/.ssh/id_ed25519_github
    case 1
        # Agent reachable and empty.
        ssh-add -q ~/.ssh/id_ed25519_github
    case '*'
        # Agent unreachable; environment.d handles the socket, not this file.
end
