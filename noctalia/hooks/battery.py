#!/usr/bin/python3 -B
"""Noctalia battery hooks. Only discharge events may request suspend."""

import os
import signal
import sys
from pathlib import Path

from hook_utils import RUNTIME, locked, optional, run
from play_warning import interrupt, play

BATTERY = Path("/sys/class/power_supply/BAT0")
STATE = (
    Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state") / "noctalia"
)
LOW = STATE / "battery-low-fired"
CRITICAL = STATE / "battery-critical-fired"
CHARGE_LIMIT = 80
LOW_PERCENT = 20
CRITICAL_PERCENT = 5
REARM_PERCENT = 10
CHARGER = RUNTIME / "noctalia-charger-state"


def charger_event(event: str) -> None:
    """Distinguish a new connection at the limit from a completed charge."""
    with locked(RUNTIME / "noctalia-charger.lock", 2):
        if event == "init":
            status = (BATTERY / "status").read_text().strip()
            initial = {"Charging": "charging", "Discharging": "discharging"}
            _ = CHARGER.write_text(initial.get(status, "full"))
            return

        try:
            previous = CHARGER.read_text()
        except FileNotFoundError:
            previous = "discharging"
        if event == "discharging":
            clip = "charger-disconnected"
        else:
            capacity = int((BATTERY / "capacity").read_text())
            if capacity >= CHARGE_LIMIT:
                event = "full"
                clip = "battery-full" if previous == "charging" else "charger-at-limit"
            elif event == "charging":
                clip = "charger-connected"
            else:
                return  # Intermediate pending-charge state below the limit.
        if previous == event:
            return
        _ = CHARGER.write_text(event)
    play(clip)


def warning(percent: int, discharging: bool) -> str | None:
    """Claim one alert per discharge cycle, including jumps past a threshold."""
    STATE.mkdir(parents=True, exist_ok=True)
    with locked(STATE / "battery-warning.lock", 2):
        if percent > REARM_PERCENT:
            CRITICAL.unlink(missing_ok=True)
        if percent > LOW_PERCENT:
            LOW.unlink(missing_ok=True)
        elif discharging:
            if percent <= CRITICAL_PERCENT:
                if not CRITICAL.exists():
                    LOW.touch()
                    CRITICAL.touch()
                    return "battery-critical"
            elif not LOW.exists():
                LOW.touch()
                return "battery-low"
    return None


def on_battery() -> bool:
    # The user may have plugged in during the announcement.
    power = optional(
        "busctl",
        "--system",
        "--timeout=2s",
        "get-property",
        "org.freedesktop.UPower",
        "/org/freedesktop/UPower",
        "org.freedesktop.UPower",
        "OnBattery",
        timeout=3,
    )
    if power in ("b true", "b false"):
        return power == "b true"
    try:
        return (BATTERY / "status").read_text().strip() == "Discharging"
    except OSError:
        return True  # Keep the last confirmed critical discharge event.


def handle_change() -> None:
    value = os.environ.get("NOCTALIA_BATTERY_PERCENT", "")
    if not value.isascii() or not value.isdecimal() or len(value) > 3:
        return
    percent = int(value)
    if percent > 100 or str(percent) != value:
        return
    clip = warning(percent, os.environ.get("NOCTALIA_BATTERY_STATE") == "discharging")
    if clip is None:
        return
    try:
        play(clip)
    except OSError as error:
        print(f"{clip}: {error}", file=sys.stderr)
    if clip != "battery-critical":
        return
    if not on_battery():
        CRITICAL.unlink(missing_ok=True)
        return
    optional(
        "notify-send",
        "-a",
        "Battery",
        "-u",
        "critical",
        "Battery critical",
        f"{percent}% - suspending to protect data.",
        timeout=3,
    )
    optional(
        "logger",
        "-t",
        "noctalia-hooks",
        f"battery critical {percent}%: lock-and-suspend",
    )
    try:
        run("noctalia", "msg", "session", "lock-and-suspend", timeout=5)
    except OSError:
        CRITICAL.unlink(missing_ok=True)  # Allow the next percentage event to retry.
        raise


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, interrupt)
    signal.signal(signal.SIGHUP, interrupt)
    try:
        if len(sys.argv) == 2 and sys.argv[1] in {
            "init",
            "charging",
            "discharging",
            "full",
        }:
            charger_event(sys.argv[1])
        elif len(sys.argv) == 1:
            handle_change()
        else:
            sys.exit(2)
    except (OSError, ValueError) as error:
        sys.exit(str(error))
