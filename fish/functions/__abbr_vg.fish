# __abbr_vg — expansion for the `vg` abbreviation: open in nvim every file
# changed since the last commit (`git diff --name-only HEAD`). Returns an
# empty string when there are no changes, so `vg` expands to nothing
# instead of running nvim with no files.
#
# Errors handled:
#   - not inside a git repository → empty (git stderr suppressed)
#   - no changes / no HEAD        → empty

function __abbr_vg --description 'nvim on files changed in git'
    git diff --name-only HEAD 2>/dev/null | string join ' '
end
