#!/usr/bin/env bash
set -euo pipefail

case ${1:-} in
dim | restore) mode=$1 ;;
*) exit 2 ;;
esac

# Resume can arrive while a DDC/CI request is still in flight.
umask 077
state="${XDG_RUNTIME_DIR:?}/noctalia-idle-brightness"
exec 9>>"$state.lock"
flock -w 10 9

# Only restore the level we changed. A scheduled or manual adjustment wins.
adjust() {
    local file="$state.$1" current=$2 max=$3 saved target
    shift 3
    if [[ $mode == dim ]]; then
        target=$((max / 5))
        ((target > 0 && current > target)) || return 0
        printf '%s %s\n' "$current" "$target" >"$file"
        "$@" "$target"
    elif [[ -f $file ]]; then
        read -r saved target <"$file"
        if [[ $current == "$target" && $saved =~ ^[0-9]+$ ]]; then
            "$@" "$saved"
        fi
        rm -f -- "$file"
    fi
}

panel=/sys/class/backlight/intel_backlight
if [[ -r $panel/brightness ]]; then
    adjust panel "$(<"$panel/brightness")" "$(<"$panel/max_brightness")" \
        busctl --system --timeout=2s call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
        org.freedesktop.login1.Session SetBrightness ssu backlight intel_backlight
fi

# DP-1 is optional. Resolve its I2C bus on each invocation, not by display index.
[[ $mode == dim || -f $state.DP-1 ]] || exit 0
for output in /sys/class/drm/card*-DP-1; do
    [[ -r $output/status && $(<"$output/status") == connected && -e $output/ddc ]] || continue
    bus=$(readlink -f "$output/ddc")
    [[ $bus =~ /i2c-([0-9]+)$ ]] || continue
    ddc=(timeout 3s ddcutil --bus "${BASH_REMATCH[1]}" --terse)
    # The monitor may still be waking up after screen-off.
    if ! result=$("${ddc[@]}" getvcp 10); then
        [[ $mode == restore ]] || exit 1
        sleep 1
        result=$("${ddc[@]}" getvcp 10)
    fi
    [[ $result =~ ^VCP[[:space:]]+10[[:space:]]+C[[:space:]]+([0-9]+)[[:space:]]+([0-9]+)$ ]] || exit 1
    adjust DP-1 "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" "${ddc[@]}" setvcp 10
    break
done
