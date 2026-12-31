#!/usr/bin/env bash
set -euo pipefail

# Noctalia sends whole percentages for the system battery.
percent="${NOCTALIA_BATTERY_PERCENT:-}"
[[ $percent =~ ^([0-9]|[1-9][0-9]|100)$ ]] || exit 0

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia"
low="$state_dir/battery-low-fired"
critical="$state_dir/battery-critical-fired"
mkdir -p "$state_dir"
exec 9>>"$state_dir/battery-warning.lock"
flock -w 2 9

# Re-arm even when charging. Keep the existing 10% hysteresis for suspend.
if ((percent > 10)) && [[ -e $critical ]]; then
    rm -f -- "$critical"
fi
if ((percent > 20)); then
    [[ ! -e $low ]] || rm -f -- "$low"
    exit 0
fi
[[ ${NOCTALIA_BATTERY_STATE:-} == discharging ]] || exit 0

if ((percent <= 5)); then
    [[ ! -e $critical ]] || exit 0
    touch "$critical" "$low"
    level=critical
else
    [[ ! -e $low ]] || exit 0
    touch "$low"
    level=low
fi
flock -u 9

# Audio or notification failures must not prevent critical battery protection.
if ! "${BASH_SOURCE[0]%/*}/play-warning.sh" "battery-$level"; then
    logger -t noctalia-hooks "battery $level: speech playback failed" || true
fi
[[ $level == critical ]] || exit 0

# A charger may have been connected during the announcement.
if [[ $(busctl --system --timeout=2s get-property org.freedesktop.UPower \
    /org/freedesktop/UPower org.freedesktop.UPower OnBattery) == 'b false' ]]; then
    rm -f -- "$critical"
    exit 0
fi
timeout 3s notify-send -a Battery -u critical "Battery critical" "${percent}% — suspending to protect data." || true
logger -t noctalia-hooks "battery critical ${percent}%: lock-and-suspend" || true
timeout 5s noctalia msg session lock-and-suspend
