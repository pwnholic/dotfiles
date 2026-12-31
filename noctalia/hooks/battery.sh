#!/usr/bin/env bash
set -euo pipefail
umask 077

battery=/sys/class/power_supply/BAT0
runtime=${XDG_RUNTIME_DIR:?}/noctalia-charger-state
state=${XDG_STATE_HOME:-$HOME/.local/state}/noctalia
low=$state/battery-low-fired
critical=$state/battery-critical-fired
limit=80
player=${BASH_SOURCE[0]%/*}/play-warning.sh

announce() {
    "$player" "$1" || echo "Playback failed: $1" >&2
}

# An AC connection at the limit is different from finishing a charge.
connection() {
    local event=$1 previous=discharging clip capacity status
    if [[ $event == init ]]; then
        read -r status <"$battery/status"
        case $status in
        Charging) event=charging ;;
        Discharging) event=discharging ;;
        *) event=full ;;
        esac
        printf '%s\n' "$event" >"$runtime"
        return
    fi
    if [[ -f $runtime ]]; then previous=$(<"$runtime"); fi
    if [[ $event == discharging ]]; then
        clip=charger-disconnected
    else
        read -r capacity <"$battery/capacity"
        [[ $capacity =~ ^[0-9]+$ ]] || {
            echo 'Invalid battery capacity' >&2; return 1
        }
        if ((10#$capacity >= limit)); then
            event=full
            clip=charger-at-limit
            if [[ $previous == charging ]]; then clip=battery-full; fi
        elif [[ $event == charging ]]; then
            clip=charger-connected
        else
            return 0
        fi
    fi
    [[ $event != "$previous" ]] || return 0
    printf '%s\n' "$event" >"$runtime"
    flock -u 9
    announce "$clip"
}

on_battery() {
    local power
    if power=$(busctl --system --timeout=2s get-property org.freedesktop.UPower \
        /org/freedesktop/UPower org.freedesktop.UPower OnBattery); then
        [[ $power == 'b true' ]]
    else
        [[ ! -r $battery/status || $(<"$battery/status") == Discharging ]]
    fi
}

percentage() {
    local percent=${NOCTALIA_BATTERY_PERCENT:-}
    [[ $percent =~ ^([0-9]|[1-9][0-9]|100)$ ]] || return 0
    if ((percent > 10)) && [[ -f $critical ]]; then rm -f -- "$critical"; fi
    if ((percent > 20)); then
        if [[ -f $low ]]; then rm -f -- "$low"; fi
        return 0
    fi
    [[ ${NOCTALIA_BATTERY_STATE:-} == discharging ]] || return 0
    mkdir -p "$state"
    if ((percent > 5)); then
        [[ ! -f $low ]] || return 0
        : >"$low"
        flock -u 9
        announce battery-low
        return
    fi
    [[ ! -f $critical ]] || return 0
    : >"$low"
    : >"$critical"
    flock -u 9
    announce battery-critical
    # The charger may have been connected during the announcement.
    if ! on_battery; then
        rm -f -- "$critical"
        return 0
    fi
    timeout 3s notify-send -a Battery -u critical 'Battery critical' "$percent% - suspending to protect data." || echo 'Battery toast failed' >&2
    timeout 2s logger -t noctalia-hooks "battery critical $percent%: lock-and-suspend" || echo 'Battery log failed' >&2
    if ! timeout 5s noctalia msg session lock-and-suspend; then
        rm -f -- "$critical"
        echo 'Could not lock and suspend; retry on next percentage change' >&2
        return 1
    fi
}

exec 9>>"${XDG_RUNTIME_DIR}/noctalia-battery.lock"
flock -w 3 9 || {
    echo 'Battery lock timed out' >&2; exit 1
}
case ${1:-percentage} in
init | charging | discharging | full) connection "$1" ;;
percentage) percentage ;;
*)
    echo 'Unknown battery event' >&2; exit 2
    ;;
esac
