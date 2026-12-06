#!/usr/bin/env bash
set -euo pipefail

# Critical battery: at <= 5% while discharging, warn and hibernate-safe
# suspend once (marker prevents repeat until recharged above 10%).
# Fired by [hooks].battery_percentage_changed.
percent="${NOCTALIA_BATTERY_PERCENT:-}"
battery_state="${NOCTALIA_BATTERY_STATE:-unknown}"
[[ "$percent" =~ ^[0-9]+$ ]] || exit 0
[[ "$battery_state" == "discharging" ]] || exit 0

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia"
marker="$state_dir/battery-critical-fired"
mkdir -p "$state_dir"

if (( percent <= 5 )); then
  [[ -e "$marker" ]] && exit 0
  touch "$marker"
  # Play the alarm before suspending. The [notification.filter.battery-critical]
  # rule mutes Noctalia's normal bell for battery critical notifications.
  pw-play "$HOME/.config/noctalia/sounds/mixkit-orchestral-emergency-alarm-2974.wav" || true
  notify-send -a Battery -u critical "Battery critical" "${percent}% — suspending to protect data."
  logger -t noctalia-hooks "battery critical ${percent}%: lock-and-suspend"
  noctalia msg session lock
  systemctl suspend
elif (( percent > 10 )); then
  rm -f "$marker"
fi
