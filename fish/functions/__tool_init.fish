# __tool_init — source a tool's fish init output through a validated cache.
#
# Usage:  __tool_init <name> <binary> [init args...]
#   e.g.  __tool_init starship starship init fish --print-full-init
#
# Why a cache: each `init fish` spawns a process (~35-45 ms). Three tools
# would add ~120 ms to every shell; from cache the same tools cost ~3 ms.
#
# Cache layout:  $XDG_CACHE_HOME/fish/<name>.fish (default ~/.cache/fish)
# First line:    "# fish-cache-v1:<name>"  — the stamp.
#
# Invariant: a cache is installed ONLY by atomic `mv` after the candidate
# passed `fish -n`. So a file at the final path is either valid or absent.
# A file without the expected stamp (older loader, hand-edited, truncated)
# is never sourced — it is regenerated.
#
# Errors handled:
#   - binary not installed              → return 1, nothing happens
#   - cache missing / empty             → generated
#   - cache stamp mismatch              → regenerated
#   - binary newer than cache           → regenerated (tool upgrade)
#   - init output empty or fails parse  → tmp removed, tool stays off
#   - cache dir cannot be created       → init directly via a temp FILE
#     (`fish -n` on stdin mangles multi-line input; never validate stdin)
#
# Scope note: every variable is local to this function. Nothing relies on
# file-level `set -l` from a conf.d file (invisible inside functions).

function __tool_init --description 'Source tool init via validated cache'
    set -l name $argv[1]
    set -l bin $argv[2]
    set -l init_args $argv[3..-1]

    set -l binpath (command -v $bin 2>/dev/null)
    test -n "$binpath"; or return 1

    set -l cache_dir (__fish_xdg cache)/fish
    set -l cache $cache_dir/$name.fish
    set -l stamp "# fish-cache-v1:$name"

    if mkdir -p $cache_dir 2>/dev/null
        # Decide whether the existing cache is usable.
        set -l usable 0
        if test -s $cache
            set -l first (head -n1 $cache 2>/dev/null)
            if test "$first" = "$stamp"; and not test $binpath -nt $cache
                set usable 1
            end
        end

        if test $usable -eq 0
            set -l tmp (mktemp $cache_dir/$name.XXXXXX 2>/dev/null)
            if test -n "$tmp"
                if echo $stamp >$tmp; and command $bin $init_args >>$tmp 2>/dev/null; and test -s $tmp; and fish -n $tmp 2>/dev/null
                    mv -f $tmp $cache
                else
                    rm -f $tmp
                end
            end
        end

        if test -s $cache
            source $cache
            return 0
        end
    end

    # Fallback: no cache available → init directly, validated via a temp file.
    set -l out (command $bin $init_args 2>/dev/null)
    test -n "$out"; or return 1
    set -l tmp (mktemp 2>/dev/null)
    test -n "$tmp"; or return 1
    printf '%s\n' $out >$tmp
    fish -n $tmp 2>/dev/null; and source $tmp
    rm -f $tmp
end
