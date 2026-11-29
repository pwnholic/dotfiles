# tsc — TypeScript compiler via Bun, without a global install.
#
# Runs the project's own TypeScript (from node_modules) when present, so the
# version always matches package.json; falls back to `bunx` (downloads and
# caches on first use). This keeps tsc out of PATH until a project asks for it.
#
# Usage: tsc [tsc args…]   e.g.  tsc --noEmit
#
# Errors handled:
#   - bun not installed        → message, return 127
#   - no TypeScript available  → bunx reports it; status passed through

function tsc --description 'TypeScript compiler via bun (project-local or bunx)'
    type -q bun; or begin
        echo "tsc: 'bun' is not installed" >&2
        return 127
    end
    if test -x node_modules/.bin/tsc
        node_modules/.bin/tsc $argv
    else
        bunx tsc $argv
    end
end
