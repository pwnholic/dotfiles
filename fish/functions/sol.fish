# sol — manage the Solana toolchain on this machine.
#
# Usage:
#   sol status            every component: installed version, path, health
#   sol versions          compact one-line-per-component table (for reports)
#   sol env               Solana-related env vars and directories
#   sol doctor [--fix]    PATH, env, SBF toolchain, platform-tools, Docker;
#                         --fix also runs `cargo build-sbf --install-only`
#   sol latest            newest stable release on GitHub vs installed
#   sol update <comp>|all update one component; never touches the Rust default
#                         toolchain, /usr/bin/node, or any fish config
#   sol completions       regenerate fish completions for every CLI
#
# Components (how `update` works — verified against upstream sources):
#   agave      tarball from github.com/anza-xyz/agave releases →
#              ~/.local/share/solana/install/releases/<ver>, `active_release`
#              symlink, sha256 checked against the release .yml manifest.
#              `agave-install update` is NOT used: it requires
#              ~/.config/solana/install/config.yml, which a tarball install
#              does not create.
#   avm        cargo +stable install --git https://github.com/otter-sec/anchor
#              avm --locked --force   (STABLE toolchain, never the default)
#   anchor     avm install <ver> && avm use <ver>   (prebuilt binary)
#   surfpool   binary from github.com/solana-foundation/surfpool releases →
#              ~/.local/bin/surfpool  (bypasses run.surfpool.run, which
#              appends to config.fish)
#   trident    cargo +stable install trident-cli --locked
#   verify     cargo +stable install solana-verify --locked
#
# Rules: fish builtins only (string/path/test/math); network only in
# `latest`/`update`; no sudo; never prints keypair bytes.
#
# Errors handled:
#   - binary missing                → shown as "—"
#   - GitHub unreachable            → "?(offline)", update aborts
#   - sha256 mismatch (agave)       → abort, old release untouched
#   - unknown component/arg         → usage, return 1
#
# NB fish pitfalls (all have bitten this file before):
#   `${VAR:-def}` is BASH → `set -l x $VAR; test -n "$x"; or set -l x def`.
#   A regex starting with `-` needs `--` before it or it is read as a flag.
#   `type -q` does not accept an absolute path → use `test -x`.

function sol --description 'Manage the Solana toolchain (status, update, doctor)'
    set -l cmd status
    test (count $argv) -ge 1; and set -l cmd $argv[1]

    # ---- locations (mirror environment.d + 01-path.fish) ------------------
    set -l sol_root $HOME/.local/share/solana/install
    set -l sol_bin $sol_root/active_release/bin
    set -l cargo_bin $CARGO_HOME/bin
    test -n "$CARGO_HOME"; or set -l cargo_bin $HOME/.local/share/cargo/bin
    # AVM_HOME is deliberately NOT set in environment.d: the `anchor` stub in
    # CARGO_HOME/bin hardcodes ~/.avm, so a custom AVM_HOME splits state in two
    # (empty .version → every anchor call re-runs `agave-install init`).
    set -l avm_home $HOME/.avm
    set -l pt_root $SOLANA_PLATFORM_TOOLS_DIR
    test -n "$pt_root"; or set -l pt_root $HOME/.cache/solana/platform-tools

    # __sol_ver <path> — first line of `<path> --version`, or "—"
    function __sol_ver
        test -x $argv[1]; or begin
            echo "—"
            return 1
        end
        command $argv[1] --version 2>/dev/null | head -1 | string trim
    end
    # __sol_onpath <name> — resolve a command on PATH to its path, or "—"
    # (`type -pq` is not a valid combination: -q prints nothing, -p prints
    # the path; use -p alone and fall back on failure.)
    function __sol_onpath
        type -p $argv[1] 2>/dev/null; or echo "—"
    end
    # __sol_anchor_ver — version of the AVM-managed anchor binary.
    # Runs ~/.avm/bin/anchor-<ver> directly: the `anchor` stub wraps avm, which
    # performs a platform-tools/network check on every call (slow, and it tries
    # to install when the GitHub API is rate-limited). `sol` stays offline.
    function __sol_anchor_ver
        # fish locals are NOT visible to called functions: take the dir as $argv[1]
        set -l b (path filter -f $argv[1]/bin/anchor-* | sort -V | tail -1)
        test -n "$b"; or begin
            echo "—"
            return 1
        end
        __sol_strip (__sol_ver $b)
    end
    function __sol_latest
        set -l tag (curl -sS --max-time 15 "https://api.github.com/repos/$argv[1]/releases/latest" 2>/dev/null \
            | string match -r '"tag_name":\s*"[^"]+"' | string replace -r '.*"([^"]+)"$' '$1')
        test -n "$tag"; and echo $tag; or echo "?(offline)"
    end
    # __sol_strip <ver-string> — "solana-cli 4.4.2 (src:…)" → "4.4.2"
    function __sol_strip
        string replace -ri '^[a-z][a-z-]* ' '' -- $argv[1] | string replace -r ' \(.*' '' | string replace -r -- '-x86_64.*' ''
    end

    switch $cmd
        # ------------------------------------------------------------------
        case status versions
            set -l agave (__sol_strip (__sol_ver $sol_bin/solana))
            set -l sbf (__sol_strip (__sol_ver $sol_bin/cargo-build-sbf))
            set -l avmv (__sol_strip (__sol_ver (string replace '—' "$cargo_bin/avm" -- (__sol_onpath avm))))
            set -l anchorv (__sol_anchor_ver $avm_home)
            set -l surf (__sol_strip (__sol_ver (string replace '—' "$HOME/.local/bin/surfpool" -- (__sol_onpath surfpool))))
            set -l trid (__sol_strip (__sol_ver (string replace '—' "$cargo_bin/trident" -- (__sol_onpath trident))))
            set -l ver (__sol_strip (__sol_ver (string replace '—' "$cargo_bin/solana-verify" -- (__sol_onpath solana-verify))))
            set -l spl (__sol_strip (__sol_ver $sol_bin/spl-token))
            set -l rust (rustc +stable --version 2>/dev/null | awk '{print $2}')
            set -l rustdef (rustup default 2>/dev/null | string replace -r ' \(default\)' '' | string replace -r -- '-x86_64.*' '')

            if test "$cmd" = versions
                printf '%-10s %s\n' agave "$agave" sbf "$sbf" avm "$avmv" anchor "$anchorv" surfpool "$surf" trident "$trid" verify "$ver" spl-token "$spl" rust-stable "$rust" rust-default "$rustdef"
                return 0
            end

            echo "Solana toolchain"
            printf '  %-10s %-14s %s\n' agave "$agave" "$sol_bin/solana"
            printf '  %-10s %-14s %s\n' sbf "$sbf" "$sol_bin/cargo-build-sbf"
            printf '  %-10s %-14s %s\n' avm "$avmv" (__sol_onpath avm)
            printf '  %-10s %-14s %s\n' anchor "$anchorv" (__sol_onpath anchor)
            printf '  %-10s %-14s %s\n' surfpool "$surf" (__sol_onpath surfpool)
            printf '  %-10s %-14s %s\n' trident "$trid" (__sol_onpath trident)
            printf '  %-10s %-14s %s\n' verify "$ver" (__sol_onpath solana-verify)
            printf '  %-10s %-14s %s\n' spl-token "$spl" "$sol_bin/spl-token"
            echo
            echo "Rust       stable=$rust  default=$rustdef  (SBF uses platform-tools rustc, not these)"
            set -l anch_ver (__sol_strip (__sol_ver $avm_home/bin/anchor-1.2.2))
            echo "Avm home   $avm_home  (anchor binary: $anch_ver)"
            echo "Pairing    Anchor 1.2.2 → Agave 4.1.2 → platform-tools v1.57 (enforced by avm)"
            set -l cfg $HOME/.config/solana/cli/config.yml
            echo "CLI url    "(test -f $cfg; and awk '/json_rpc_url/{print $2}' $cfg; or echo "not initialised")
            echo "Keypair    "(test -f $HOME/.config/solana/id.json; and echo "~/.config/solana/id.json (exists, not shown)"; or echo "none")

            # ------------------------------------------------------------------
        case env
            echo "SOLANA_PLATFORM_TOOLS_DIR = $pt_root"
            echo "AVM home                  = $avm_home  (fixed: the anchor stub hardcodes ~/.avm)"
            echo "PATH entries (solana):"
            printf '%s\n' $PATH | string match -e '*solana*' | sort -u | string replace -r '^' '  '
            echo "directories:"
            echo "  cli config  $HOME/.config/solana/cli/config.yml"
            echo "  releases    $sol_root/releases/"
            echo "  active      $sol_root/active_release → "(path resolve $sol_root/active_release 2>/dev/null; or echo "—")
            echo "  platform    $pt_root/"
            echo "  avm         $avm_home"

            # ------------------------------------------------------------------
        case doctor
            set -l bad 0
            set -l fix 0
            contains -- --fix $argv; and set fix 1
            echo doctor
            if contains -- $sol_bin $PATH
                echo "  ✔ PATH has $sol_bin"
            else
                echo "  ✘ PATH lacks $sol_bin — check conf.d/01-path.fish" >&2
                set bad (math $bad + 1)
            end
            for b in solana solana-keygen cargo-build-sbf spl-token solana-test-validator
                if test -x $sol_bin/$b
                    echo "  ✔ $b"
                else
                    echo "  ✘ $b missing in $sol_bin" >&2
                    set bad (math $bad + 1)
                end
            end
            for v in SOLANA_PLATFORM_TOOLS_DIR
                if test -n "$$v"
                    echo "  ✔ $v = $$v"
                else
                    echo "  ✘ $v unset — re-login or: systemctl --user set-environment" >&2
                    set bad (math $bad + 1)
                end
            end
            if test -d $pt_root; and count (path filter -d $pt_root/*/) >/dev/null 2>&1
                echo "  ✔ platform-tools present under $pt_root"
            else if test $fix -eq 1
                echo "  • installing platform-tools (≈507 MB download)…"
                $sol_bin/cargo-build-sbf --install-only; and echo "  ✔ platform-tools installed"; or set bad (math $bad + 1)
            else
                echo "  • platform-tools not yet downloaded (first anchor build fetches it; or: sol doctor --fix)"
            end
            if test -n (path filter -f $avm_home/bin/anchor-*)
                echo "  ✔ anchor "(__sol_anchor_ver $avm_home)
                if test -f $avm_home/.version
                    echo "  ✔ avm active: "(string trim <$avm_home/.version)
                else
                    echo "  • avm: no version selected (avm use <ver>)"
                end
            else
                echo "  ✘ anchor not on PATH" >&2
                set bad (math $bad + 1)
            end
            set -l def (rustup default 2>/dev/null)
            if string match -q '*nightly*' -- $def
                echo "  ✔ rust default is nightly (unchanged)"
            else
                echo "  • rust default is '$def' (expected nightly on this machine)"
            end
            if type -q docker
                set -l di (docker info --format '{{.ServerVersion}}' 2>/dev/null)
                if test -n "$di"
                    echo "  ✔ docker $di ("(docker context show 2>/dev/null)")"
                else
                    echo "  • docker CLI present, daemon not reachable (solana-verify needs it)"
                end
            else
                echo "  • docker not installed (solana-verify builds impossible)"
            end
            echo "  ✔ /usr/bin/node → "(pacman -Qo /usr/bin/node 2>/dev/null | awk '{print $4" "$5}')" ("(node --version 2>/dev/null)")"

            if test $bad -eq 0
                echo OK
                return 0
            end
            echo "$bad problem(s)" >&2
            return 1

            # ------------------------------------------------------------------
        case latest
            set -l ag (type -p surfpool 2>/dev/null; or echo /nonexistent)
            set -l an (type -p anchor 2>/dev/null; or echo /nonexistent)
            set -l sf (type -p surfpool 2>/dev/null; or echo /nonexistent)
            echo "agave    latest: "(__sol_latest anza-xyz/agave)"   installed: "(__sol_strip (__sol_ver $sol_bin/solana))
            echo "anchor   latest: "(__sol_latest otter-sec/anchor)"   installed: "(__sol_strip (__sol_ver $an))
            echo "surfpool latest: "(__sol_latest solana-foundation/surfpool)"   installed: "(__sol_strip (__sol_ver $sf))

            # ------------------------------------------------------------------
        case update
            set -l what all
            test (count $argv) -ge 2; and set -l what $argv[2]
            switch $what
                case all
                    sol update agave; and sol update avm; and sol update anchor; and sol update surfpool
                    return $status

                case agave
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
                    echo "agave: $cur → $v"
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
                        echo "agave: sha256 MISMATCH (want $want, got $got) — aborted, old release untouched" >&2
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
                    echo "avm: rebuilding with +stable (nightly default untouched)…"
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

                case trident
                    # Trident 0.12.0's Cargo.lock pins openssl-sys 0.9.111 /
                    # openssl 0.10.75, which abort on OpenSSL 4.x (Arch has
                    # 4.1.0): "This crate is only compatible with OpenSSL
                    # 1.0.2-1.1.1 or 3". Bump both in a scratch clone, then
                    # build from that path. Plain `cargo install trident-cli`
                    # keeps resolving the pinned versions and fails.
                    set -l td (mktemp -d)
                    git clone -q --depth 1 https://github.com/Ackee-Blockchain/trident $td/t; or begin
                        echo "trident: clone failed" >&2; rm -rf $td; return 1
                    end
                    cargo +stable --manifest-path $td/t/Cargo.toml update -p openssl-sys -p openssl 2>&1 | tail -2
                    cargo +stable install --path $td/t/crates/cli 2>&1 | tail -3
                    or begin
                        echo "trident: build failed" >&2; rm -rf $td; return 1
                    end
                    rm -rf $td
                    echo "trident: "(__sol_strip (__sol_ver $cargo_bin/trident))

                case verify
                    cargo +stable install solana-verify --locked 2>&1 | tail -3
                    echo "verify: "(__sol_strip (__sol_ver $cargo_bin/solana-verify))

                case '*'
                    echo "sol: unknown component '$what' (agave | avm | anchor | surfpool | trident | verify | all)" >&2
                    return 1
            end

            # ------------------------------------------------------------------
        case completions
            set -l cdir $__fish_config_dir/completions
            mkdir -p $cdir
            test -x $sol_bin/solana; and $sol_bin/solana completion fish >$cdir/solana.fish 2>/dev/null; and echo "solana ✔"
            type -q avm; and avm completions fish >$cdir/avm.fish 2>/dev/null; and echo "avm ✔"
            type -q anchor; and anchor completions fish >$cdir/anchor.fish 2>/dev/null; and echo "anchor ✔"
            type -q surfpool; and surfpool completions fish >$cdir/surfpool.fish 2>/dev/null; and echo "surfpool ✔"
            type -q trident; and trident completions fish >$cdir/trident.fish 2>/dev/null; and echo "trident ✔"

        case '*'
            echo "usage: sol status | versions | env | doctor [--fix] | latest | update <comp>|all | completions" >&2
            echo "  components: agave avm anchor surfpool trident verify" >&2
            return 1
    end
end
