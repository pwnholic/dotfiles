#!/usr/bin/env bash
set -euo pipefail
umask 077
case ${1:-} in
dim | restore) mode=$1 ;;
*)
    echo 'Usage: idle-brightness.sh dim|restore' >&2; exit 2
    ;;
esac
state=${XDG_RUNTIME_DIR:?}/noctalia-idle-brightness
exec 9>>"$state.lock"
flock -w 12 9 || {
    echo 'Brightness lock timed out' >&2; exit 1
}

# Restore only our own change, not a later manual or scheduled adjustment.
adjust() {
    local file=$state.$1 current=$2 maximum=$3 identity=$4 saved target original
    shift 4
    [[ $current =~ ^[0-9]{1,9}$ && $maximum =~ ^[0-9]{1,9}$ ]] || return 1
    current=$((10#$current))
    maximum=$((10#$maximum))
    if [[ $mode == dim ]]; then
        target=$((maximum / 5))
        ((target > 0 && current > target && current <= maximum)) || return 0
        printf '%s %s %s\n' "$current" "$target" "$identity" >"$file" || return 1
        if ! "$@" "$target"; then
            rm -f -- "$file"
            return 1
        fi
    elif [[ -f $file ]]; then
        if read -r saved target original <"$file" &&
            [[ $original == "$identity" && $current == "$target" && $saved =~ ^[0-9]{1,9}$ ]] &&
            ((10#$saved > 0 && 10#$saved <= maximum)); then
            "$@" "$((10#$saved))" || return 1
        fi
        rm -f -- "$file"
    fi
}

status=0
panel=/sys/class/backlight/intel_backlight
if [[ -r $panel/brightness && -r $panel/max_brightness ]]; then
    adjust panel "$(<"$panel/brightness")" "$(<"$panel/max_brightness")" intel_backlight \
        busctl --system --timeout=2s call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
        org.freedesktop.login1.Session SetBrightness ssu backlight intel_backlight || status=1
fi
[[ $mode == dim || -f $state.DP-1 ]] || exit "$status"
for output in /sys/class/drm/card*-DP-1; do
    [[ -r $output/status && $(<"$output/status") == connected && -e $output/ddc ]] || continue
    bus=$(readlink -f "$output/ddc")
    [[ $bus =~ /i2c-([0-9]+)$ ]] || continue
    ddc=(timeout -k 1s 3s ddcutil --bus "${BASH_REMATCH[1]}" --terse)
    # A different monitor can occupy DP-1 after a hotplug while idle.
    [[ -r $output/edid ]] || continue
    identity=$(sha256sum <"$output/edid")
    identity=${identity%% *}
    if ! result=$("${ddc[@]}" getvcp 10); then
        [[ $mode == restore ]] || exit 1
        sleep 1 # DP-1 may still be waking after screen-off.
        result=$("${ddc[@]}" getvcp 10)
    fi
    [[ $result =~ ^VCP[[:space:]]+10[[:space:]]+C[[:space:]]+([0-9]+)[[:space:]]+([0-9]+)$ ]] || {
        echo 'Invalid DDC brightness' >&2; exit 1
    }
    adjust DP-1 "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" "$identity" "${ddc[@]}" setvcp 10
    break
done
exit "$status"
