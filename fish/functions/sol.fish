# sol -- manage the Solana tools installed on this machine.
#
# Only installed components are managed here (inventory, 2026-12-06):
#   agave      solana CLI 4.4.2 + cargo-build-sbf + spl-token, tarball
#              from github.com/anza-xyz/agave releases ->
#              $XDG_DATA_HOME/solana/releases/<ver>, active_release
#              symlink, sha256 checked against the release .yml manifest.
#              Ships solana, solana-keygen, cargo-build-sbf, spl-token,
#              solana-test-validator.
#   avm        cargo +stable install --git https://github.com/otter-sec/anchor
#              avm --locked --force (STABLE toolchain, never the default)
#   anchor     avm install <ver> && avm use <ver> (prebuilt binary,
#              falls back to --from-source; see update case below)
#   surfpool   binary from github.com/solana-foundation/surfpool
#              releases -> ~/.local/bin/surfpool
#
# Deliberately NOT managed (not installed here -- add a component only
# when it actually gets installed): trident, solana-verify.
#
# Usage:
#   sol status            every managed component: version, path, health
#   sol versions          compact one-line-per-component table (for reports)
#   sol env               Solana-related env vars and directories
#   sol doctor [--fix]    PATH, agave binaries, platform-tools, anchor/avm;
#                         --fix also runs `cargo build-sbf --install-only`
#   sol latest            newest stable release on GitHub vs installed
#   sol update <comp>|all update one installed component; never touches
#                         the Rust default toolchain, /usr/bin/node, or
#                         any fish config
#   sol completions       regenerate fish completions for installed CLIs
#                         (avm, anchor, surfpool -- see the case below for
#                         why solana itself is skipped)
#
# Rules: fish builtins only (string/path/test/math); network only in
# `latest`/`update`; no sudo; never prints keypair bytes.
#
# Errors handled:
#   - binary missing                -> shown as "---" in status; update of
#                                      that component refuses to run
#   - GitHub unreachable            -> "?(offline)", update aborts
#   - sha256 mismatch (agave)       -> abort, old release untouched
#   - unknown/uninstalled component -> usage, return 1
#   - anchor completions hangs      -> 20s timeout in `completions`;
#                                      the previous completion file is kept
#
# NB fish pitfalls (all have bitten this file before):
#   `${VAR:-def}` is BASH -> `set -l x $VAR; test -n "$x"; or set -l x def`.
#   A regex starting with `-` needs `--` before it or it is read as a flag.
#   `type -q` does not accept an absolute path -> use `test -x`.

function sol --description 'Manage the installed Solana toolchain (status, update, doctor)'
    set -l cmd status
    test (count $argv) -ge 1; and set -l cmd $argv[1]

    # locations (mirror environment.d + 00-environment.fish)
    set -l data_home $XDG_DATA_HOME
    test -n "$data_home"; or set data_home $HOME/.local/share
    set -l sol_root $data_home/solana
    set -l sol_bin $sol_root/active_release/bin
    set -l cargo_bin $CARGO_HOME/bin
    test -n "$CARGO_HOME"; or set cargo_bin $data_home/cargo/bin
    # AVM_HOME is set by environment.d; fall back to the XDG location for
    # shells that did not import it.
    set -l avm_home $AVM_HOME
    test -n "$avm_home"; or set avm_home $data_home/avm
    set -l pt_root $SOLANA_PLATFORM_TOOLS_DIR
    test -n "$pt_root"; or set pt_root $HOME/.cache/solana/platform-tools

    # __sol_ver <path> -- first line of `<path> --version`, or "---"
    function __sol_ver
        test -x $argv[1]; or begin
            echo ---
            return 1
        end
        command $argv[1] --version 2>/dev/null | head -1 | string trim
    end
    # __sol_onpath <name> -- resolve a command on PATH to its path, or "---"
    # (`type -pq` is not a valid combination: -q prints nothing, -p prints
    # the path; use -p alone and fall back on failure.)
    function __sol_onpath
        type -p $argv[1] 2>/dev/null; or echo ---
    end
    # __sol_anchor_ver -- version of the AVM-managed anchor binary.
    # Runs $AVM_HOME/bin/anchor-<ver> directly: the `anchor` stub wraps avm, which
    # performs a platform-tools/network check on every call (slow, and it tries
    # to install when the GitHub API is rate-limited). `sol` stays offline.
    function __sol_anchor_ver
        # fish locals are NOT visible to called functions: take the dir as $argv[1]
        set -l b (path filter -f $argv[1]/bin/anchor-* | sort -V | tail -1)
        test -n "$b"; or begin
            echo ---
            return 1
        end
        __sol_strip (__sol_ver $b)
    end
    function __sol_latest
        set -l tag (curl -sS --max-time 15 "https://api.github.com/repos/$argv[1]/releases/latest" 2>/dev/null \
            | string match -r '"tag_name":\s*"[^"]+"' | string replace -r '.*"([^"]+)"$' '$1')
        test -n "$tag"; and echo $tag; or echo "?(offline)"
    end
    # __sol_strip <ver-string> -- "solana-cli 4.4.2 (src:...)" -> "4.4.2"
    function __sol_strip
        string replace -ri '^[a-z][a-z-]* ' '' -- $argv[1] | string replace -r ' \(.*' '' | string replace -r -- '-x86_64.*' ''
    end

    switch $cmd
        case status versions
            set -l agave (__sol_strip (__sol_ver $sol_bin/solana))
            set -l sbf (__sol_strip (__sol_ver $sol_bin/cargo-build-sbf))
            set -l avmv (__sol_strip (__sol_ver (string replace -- '---' "$cargo_bin/avm" (__sol_onpath avm))))
            set -l anchorv (__sol_anchor_ver $avm_home)
            set -l surf (__sol_strip (__sol_ver (string replace -- '---' "$HOME/.local/bin/surfpool" (__sol_onpath surfpool))))
            set -l spl (__sol_strip (__sol_ver $sol_bin/spl-token))
            set -l rust (rustc +stable --version 2>/dev/null | awk '{print $2}')
            set -l rustdef (rustup default 2>/dev/null | string replace -r ' \(default\)' '' | string replace -r -- '-x86_64.*' '')

            if test "$cmd" = versions
                printf '%-10s %s\n' agave "$agave" sbf "$sbf" avm "$avmv" anchor "$anchorv" surfpool "$surf" spl-token "$spl" rust-stable "$rust" rust-default "$rustdef"
                return 0
            end

            echo "Solana toolchain (installed only)"
            printf '  %-10s %-14s %s\n' agave "$agave" "$sol_bin/solana"
            printf '  %-10s %-14s %s\n' sbf "$sbf" "$sol_bin/cargo-build-sbf"
            printf '  %-10s %-14s %s\n' avm "$avmv" (__sol_onpath avm)
            printf '  %-10s %-14s %s\n' anchor "$anchorv" (__sol_onpath anchor)
            printf '  %-10s %-14s %s\n' surfpool "$surf" (__sol_onpath surfpool)
            printf '  %-10s %-14s %s\n' spl-token "$spl" "$sol_bin/spl-token"
            echo
            echo "Rust       stable=$rust  default=$rustdef  (SBF uses platform-tools rustc, not these)"
            set -l anch_ver (__sol_anchor_ver $avm_home)
            echo "Avm home   $avm_home  (anchor binary: $anch_ver)"
            set -l cfg $HOME/.config/solana/cli/config.yml
            echo "CLI url    "(test -f $cfg; and awk '/json_rpc_url/{print $2}' $cfg; or echo "not initialised")
            echo "Keypair    "(test -f $HOME/.config/solana/id.json; and echo "~/.config/solana/id.json (exists, not shown)"; or echo "none")

        case env
            echo "SOLANA_PLATFORM_TOOLS_DIR = $pt_root"
            echo "AVM home                  = $avm_home"
            echo "PATH entries (solana):"
            printf '%s\n' $PATH | string match -e '*solana*' | sort -u | string replace -r '^' '  '
            echo "directories:"
            echo "  cli config  $HOME/.config/solana/cli/config.yml"
            echo "  releases    $sol_root/releases/"
            echo "  active      $sol_root/active_release -> "(path resolve $sol_root/active_release 2>/dev/null; or echo "---")
            echo "  platform    $pt_root/"
            echo "  avm         $avm_home"

        case doctor
            set -l bad 0
            set -l fix 0
            contains -- --fix $argv; and set fix 1
            echo doctor
            if contains -- $sol_bin $PATH
                echo "  OK PATH has $sol_bin"
            else
                echo "  XX PATH lacks $sol_bin -- check conf.d/00-environment.fish" >&2
                set bad (math $bad + 1)
            end
            for b in solana solana-keygen cargo-build-sbf spl-token solana-test-validator
                if test -x $sol_bin/$b
                    echo "  OK $b"
                else
                    echo "  XX $b missing in $sol_bin" >&2
                    set bad (math $bad + 1)
                end
            end
            for v in SOLANA_PLATFORM_TOOLS_DIR
                if test -n "$$v"
                    echo "  OK $v = $$v"
                else
                    echo "  XX $v unset -- re-login or: systemctl --user set-environment" >&2
                    set bad (math $bad + 1)
                end
            end
            set -l pt_dirs
            test -d $pt_root; and set pt_dirs (path filter -d $pt_root/*)
            if test (count $pt_dirs) -gt 0
                echo "  OK platform-tools present under $pt_root"
            else if test $fix -eq 1
                echo "  * installing platform-tools (approx. 507 MB download)..."
                $sol_bin/cargo-build-sbf --install-only; and echo "  OK platform-tools installed"; or set bad (math $bad + 1)
            else
                echo "  * platform-tools not yet downloaded (first anchor build fetches it; or: sol doctor --fix)"
            end
            if test -n (path filter -f $avm_home/bin/anchor-*)
                echo "  OK anchor "(__sol_anchor_ver $avm_home)
                if test -f $avm_home/.version
                    echo "  OK avm active: "(string trim <$avm_home/.version)
                else
                    echo "  * avm: no version selected (avm use <ver>)"
                end
            else
                echo "  XX anchor not on PATH" >&2
                set bad (math $bad + 1)
            end
            set -l def (rustup default 2>/dev/null | string replace -r ' \(default\)' '' | string replace -r -- '-x86_64.*' '')
            echo "  * rust default is '$def' (avm builds pin +stable; SBF uses platform-tools)"

            if test $bad -eq 0
                echo OK
                return 0
            end
            echo "$bad problem(s)" >&2
            return 1

        case latest
            set -l ag $sol_bin/solana
            set -l sf (type -p surfpool 2>/dev/null; or echo /nonexistent)
            echo "agave    latest: "(__sol_latest anza-xyz/agave)"   installed: "(__sol_strip (__sol_ver $ag))
            echo "anchor   latest: "(__sol_latest otter-sec/anchor)"   installed: "(__sol_anchor_ver $avm_home)
            echo "surfpool latest: "(__sol_latest solana-foundation/surfpool)"   installed: "(__sol_strip (__sol_ver $sf))

        case update
            set -l what all
            test (count $argv) -ge 2; and set -l what $argv[2]
            switch $what
                case all
                    sol update agave; and sol update avm; and sol update anchor; and sol update surfpool
                    return $status

                case agave
                    test -x $sol_bin/solana; or begin
                        echo "agave: not installed at $sol_bin/solana -- skipping" >&2
                        return 1
                    end
                    set -l cur (__sol_strip (__sol_ver $sol_bin/solana))
                    set -l tag (__sol_latest anza-xyz/agave)
                    string match -q 'v*' -- $tag; or begin
                        echo "agave: could not resolve latest ($tag)" >&2
                        return 1
                    end
                    set -l v (string replace -r '^v' '' -- $tag)
                    if test "$v" = "$cur"
                        echo "agave: $cur is latest"
                        return 0
                    end
                    echo "agave: $cur -> $v"
                    set -l name solana-release-x86_64-unknown-linux-gnu
                    set -l url https://github.com/anza-xyz/agave/releases/download/$tag/$name.tar.bz2
                    set -l tmp (mktemp -d)
                    curl -sSfL --retry 3 -o $tmp/$name.tar.bz2 $url; or begin
                        echo "agave: download failed: $url" >&2
                        rm -rf $tmp
                        return 1
                    end
                    set -l want (curl -sSfL --max-time 20 $url.yml 2>/dev/null | awk '/sha256:/{print $2; exit}')
                    set -l got (sha256sum $tmp/$name.tar.bz2 | awk '{print $1}')
                    if test -n "$want"; and test "$want" != "$got"
                        echo "agave: sha256 MISMATCH (want $want, got $got) -- aborted, old release untouched" >&2
                        rm -rf $tmp
                        return 1
                    end
                    mkdir -p $sol_root/releases/$v
                    tar -xjf $tmp/$name.tar.bz2 -C $sol_root/releases/$v --strip-components=1; or begin
                        echo "agave: extract failed" >&2
                        rm -rf $tmp $sol_root/releases/$v
                        return 1
                    end
                    ln -sfn $sol_root/releases/$v $sol_root/active_release
                    rm -rf $tmp
                    echo "agave: now "$sol_bin/solana --version | string replace 'solana-cli ' '' | string replace -r ' \(.*' ''

                case avm
                    test -x $cargo_bin/avm; or begin
                        echo "avm: not installed at $cargo_bin/avm -- skipping" >&2
                        return 1
                    end
                    echo "avm: rebuilding with +stable (rust default untouched)..."
                    cargo +stable install --git https://github.com/otter-sec/anchor avm --locked --force 2>&1 | tail -3
                    echo "avm: "$cargo_bin/avm --version

                case anchor
                    type -q avm; or begin
                        echo "anchor: avm not installed (sol update avm)" >&2
                        return 1
                    end
                    set -l tag (__sol_latest otter-sec/anchor)
                    string match -q 'v*' -- $tag; or begin
                        echo "anchor: could not resolve latest ($tag)" >&2
                        return 1
                    end
                    set -l v (string replace -r '^v' '' -- $tag)
                    # Prebuilt download needs a sigstore attestation from GitHub;
                    # under the anonymous API rate limit that returns 403 and avm
                    # (correctly) refuses the binary. Fall back to a source build.
                    avm install $v; or avm install $v --from-source
                    avm use $v
                    echo "anchor: "$cargo_bin/anchor --version

                case surfpool
                    test -x $HOME/.local/bin/surfpool; or begin
                        echo "surfpool: not installed at $HOME/.local/bin/surfpool -- skipping" >&2
                        return 1
                    end
                    set -l tag (__sol_latest solana-foundation/surfpool)
                    string match -q 'v*' -- $tag; or begin
                        echo "surfpool: could not resolve latest ($tag)" >&2
                        return 1
                    end
                    set -l tmp (mktemp -d)
                    set -l url https://github.com/solana-foundation/surfpool/releases/download/$tag/surfpool-linux-x64.tar.gz
                    curl -sSfL --retry 3 -o $tmp/surfpool.tar.gz $url; or begin
                        echo "surfpool: download failed: $url" >&2
                        rm -rf $tmp
                        return 1
                    end
                    tar -xzf $tmp/surfpool.tar.gz -C $tmp; or begin
                        echo "surfpool: extract failed" >&2
                        rm -rf $tmp
                        return 1
                    end
                    install -m 755 $tmp/surfpool $HOME/.local/bin/surfpool
                    rm -rf $tmp
                    echo "surfpool: "$HOME/.local/bin/surfpool --version

                case '*'
                    echo "sol: unknown or uninstalled component '$what' (installed: agave | avm | anchor | surfpool)" >&2
                    return 1
            end

        case completions
            set -l cdir $__fish_config_dir/completions
            mkdir -p $cdir
            # Only installed CLIs, and only ones that can emit fish
            # completions. solana is skipped: the installed agave
            # `solana completion` rejects a fish argument and its bare
            # output is bash, not fish. trident is not installed.
            # Output goes to a temp file first and is moved into place
            # only on success, so a failure cannot truncate the
            # completion file already in use. anchor gets a 20s timeout:
            # its avm wrapper can hang on network/platform checks.
            for c in avm anchor
                type -q $c; or continue
                set -l tmp (mktemp $cdir/$c.XXXXXX)
                timeout 20 $c completions fish >$tmp 2>/dev/null
                if test $status -eq 0; and test -s $tmp
                    mv -f $tmp $cdir/$c.fish
                    printf '%s OK\n' $c
                else
                    rm -f $tmp
                    printf '%s FAILED (20s timeout or error) -- old completion kept\n' $c >&2
                end
            end
            if type -q surfpool
                # surfpool writes ./surfpool.fish in the cwd and prints only
                # a confirmation, so run it inside $cdir instead of
                # redirecting stdout (which captures the confirmation text).
                pushd $cdir >/dev/null 2>&1
                surfpool completions fish >/dev/null 2>&1
                set -l rc $status
                popd >/dev/null 2>&1
                test $rc -eq 0; and echo "surfpool OK"
            end

        case '*'
            echo "usage: sol status | versions | env | doctor [--fix] | latest | update <comp>|all | completions" >&2
            echo "  installed components: agave avm anchor surfpool" >&2
            return 1
    end
end
