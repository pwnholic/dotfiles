#!/usr/bin/env bash
set -euo pipefail

# Power policy on battery transitions (laptop):
#   discharging -> power-saver (unless user already chose it manually low)
#   charging    -> balanced
# Fired by [hooks].battery_discharging / battery_charging.
# A marker file lets a manual power-set win until the next transition.
state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia"
marker="$state_dir/power-manual"

case "${1:-}" in
  discharging)
    rm -f "$marker"
    noctalia msg power-set power-saver
    ;;
  charging)
    rm -f "$marker"
    noctalia msg power-set balanced
    ;;
esac
logger -t noctalia-hooks "power policy: ${1:-?}"
