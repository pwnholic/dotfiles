#!/usr/bin/env bash
set -euo pipefail
umask 077

battery=/sys/class/power_supply/BAT0
runtime=${XDG_RUNTIME_DIR:?}/noctalia-charger-state
# Per-session markers must not survive an offline recharge or a reboot.
low=$XDG_RUNTIME_DIR/noctalia-battery-low
critical=$XDG_RUNTIME_DIR/noctalia-battery-critical
limit=80
player=${BASH_SOURCE[0]%/*}/play-warning.sh

announce() {
    "$player" "$1" 9>&- || echo "Playback failed: $1" >&2
}

valid_percent() { [[ $1 =~ ^([0-9]|[1-9][0-9]|100)$ ]]; }

rearm() {
    if (($1 > 10)) && [[ -f $critical ]]; then rm -f -- "$critical" || echo 'Cannot rearm critical alert' >&2; fi
    if (($1 > 20)) && [[ -f $low ]]; then rm -f -- "$low" || echo 'Cannot rearm low alert' >&2; fi
}

on_battery() {
    local power
    if power=$(busctl --system --timeout=2s get-property org.freedesktop.UPower \
        /org/freedesktop/UPower org.freedesktop.UPower OnBattery); then
        case $power in
        'b true') return 0 ;;
        'b false') return 1 ;;
        esac
    fi
    [[ ! -r $battery/status || $(<"$battery/status") == Discharging ]]
}

protect() {
    # Keep the lock through suspend dispatch. A killed or failed request must
    # never leave a success marker that suppresses the next critical event.
    [[ ! -f $critical ]] || return 0
    announce battery-critical
    timeout 2s logger -t noctalia-hooks "battery critical $1%: checking power before suspend" || echo 'Battery log failed' >&2
    if ! on_battery; then return 0; fi
    if ! timeout -k 1s 5s noctalia msg session lock-and-suspend; then
        echo 'Could not lock and suspend; retry on next percentage change' >&2
        return 1
    fi
    printf '%s\n' "$1" >"$critical" || echo 'Cannot save critical alert state' >&2
}

percentage() {
    local percent=$1
    valid_percent "$percent" || return 0
    rearm "$percent"
    [[ $2 == discharging ]] && ((percent <= 20)) || return 0
    if ((percent <= 5)); then
        printf '%s\n' "$percent" >"$low" || echo 'Cannot save low alert state' >&2
        protect "$percent"
    elif [[ ! -f $low ]]; then
        printf '%s\n' "$percent" >"$low" || echo 'Cannot save low alert state' >&2
        flock -u 9
        announce battery-low
    fi
}

connection() {
    local event=$1 previous=discharging clip capacity status
    read -r capacity <"$battery/capacity"
    valid_percent "$capacity" || {
        echo 'Invalid battery capacity' >&2; return 1
    }
    rearm "$capacity"
    if [[ $event == init ]]; then
        read -r status <"$battery/status"
        case $status in
        Charging) event=charging ;;
        Discharging) event=discharging ;;
        *) event=full ;;
        esac
        printf '%s\n' "$event" >"$runtime" || echo 'Cannot initialize charger state' >&2
        return
    fi
    if [[ -f $runtime ]]; then previous=$(<"$runtime"); fi
    if [[ $event == discharging ]]; then
        clip=charger-disconnected
    elif ((capacity >= limit)); then
        event=full
        clip=charger-at-limit
        if [[ $previous == charging ]]; then clip=battery-full; fi
    elif [[ $event == charging ]]; then
        clip=charger-connected
    else
        return 0
    fi
    printf '%s\n' "$event" >"$runtime" || echo 'Cannot save charger state' >&2
    if [[ $event == discharging ]] && ((capacity <= 20)); then
        percentage "$capacity" discharging
    elif [[ $event != "$previous" ]]; then
        flock -u 9
        announce "$clip"
    fi
}

# State storage is not a prerequisite for the last-resort power action.
if ! exec 9>>"$XDG_RUNTIME_DIR/noctalia-battery.lock"; then
    echo 'Battery lock unavailable' >&2
    read -r capacity <"$battery/capacity"
    if valid_percent "$capacity" && ((capacity <= 5)) && on_battery; then protect "$capacity"; fi
    exit 1
fi
flock -w 20 9 || {
    echo 'Battery lock timed out' >&2; exit 1
}
case ${1:-percentage} in
init | charging | discharging | full) connection "$1" ;;
percentage) percentage "${NOCTALIA_BATTERY_PERCENT:-}" "${NOCTALIA_BATTERY_STATE:-}" ;;
*)
    echo 'Unknown battery event' >&2; exit 2
    ;;
esac
