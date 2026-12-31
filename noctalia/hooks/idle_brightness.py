#!/usr/bin/python3 -B
"""Dim the laptop panel and optional DP-1 independently, then restore on activity."""

import os
import sys
import time
from collections.abc import Callable
from pathlib import Path

from hook_utils import RUNTIME, locked, run

PANEL = Path("/sys/class/backlight/intel_backlight")
DRM = Path("/sys/class/drm")
STATE = RUNTIME / "noctalia-idle-brightness"


def adjust(
    state: Path, dim: bool, current: int, maximum: int, set_level: Callable[[int], None]
) -> None:
    if dim:
        target = maximum // 5
        if not 0 < target < current <= maximum:
            return
        _ = state.write_text(f"{current} {target}\n")
        try:
            set_level(target)
        except OSError:
            state.unlink(missing_ok=True)
            raise
        return

    try:
        saved, previous_target = map(int, state.read_text().split())
    except FileNotFoundError:
        return
    except ValueError:
        state.unlink(missing_ok=True)
        raise ValueError(f"Invalid saved brightness: {state.name}") from None
    # Manual changes and scheduled brightness take precedence over our snapshot.
    if current == previous_target and 0 < saved <= maximum:
        set_level(saved)
    state.unlink(missing_ok=True)


def panel(dim: bool) -> None:
    if not (PANEL / "brightness").exists():
        return

    def set_level(value: int) -> None:
        _ = run(
            "busctl",
            "--system",
            "--timeout=2s",
            "call",
            "org.freedesktop.login1",
            "/org/freedesktop/login1/session/auto",
            "org.freedesktop.login1.Session",
            "SetBrightness",
            "ssu",
            "backlight",
            PANEL.name,
            str(value),
            timeout=3,
        )

    adjust(
        STATE.with_suffix(".panel"),
        dim,
        int((PANEL / "brightness").read_text()),
        int((PANEL / "max_brightness").read_text()),
        set_level,
    )


def external_bus() -> str | None:
    for output in DRM.glob("card*-DP-1"):
        link = output / "ddc"
        if not link.exists() or (output / "status").read_text().strip() != "connected":
            continue
        bus = link.resolve().name.removeprefix("i2c-")
        if bus.isdecimal():
            return bus
    return None


def external(dim: bool) -> None:
    state = STATE.with_suffix(".DP-1")
    if not dim and not state.exists():
        return
    bus = external_bus()
    if bus is None:
        return
    ddc = ("ddcutil", "--bus", bus, "--terse")

    def set_level(value: int) -> None:
        _ = run(*ddc, "setvcp", "10", str(value), timeout=3)

    try:
        result = run(*ddc, "getvcp", "10", timeout=3)
    except OSError:
        if dim:
            raise
        # After DPMS off, DP-1 may still be waking up.
        time.sleep(1)
        result = run(*ddc, "getvcp", "10", timeout=3)
    match result.split():
        case ["VCP", "10", "C", current, maximum]:
            adjust(state, dim, int(current), int(maximum), set_level)
        case _:
            raise ValueError("Unexpected DDC/CI brightness response")


def main() -> int:
    if sys.argv[1:] not in (["dim"], ["restore"]):
        return 2
    _ = os.umask(0o077)
    status = 0
    with locked(STATE.with_suffix(".lock"), 10):
        for display in (panel, external):
            try:
                display(sys.argv[1] == "dim")
            except (OSError, ValueError) as error:
                print(f"{display.__name__}: {error}", file=sys.stderr)
                status = 1
    return status


if __name__ == "__main__":
    try:
        sys.exit(main())
    except OSError as error:
        sys.exit(str(error))
