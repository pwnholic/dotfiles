#!/usr/bin/env bash
set -euo pipefail

# Power policy on AC/battery transitions (laptop):
#   discharging -> power-saver
#   charging    -> balanced
# Fired by [hooks].battery_discharging / battery_charging. A manual profile set
# between transitions is left alone until the next transition.
case "${1:-}" in
  discharging) noctalia msg power-set power-saver ;;
  charging)    noctalia msg power-set balanced ;;
esac
logger -t noctalia-hooks "power policy: ${1:-?}"
