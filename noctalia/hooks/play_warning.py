#!/usr/bin/python3 -B
"""Play an offline warning, temporarily adjusting only a verified speaker."""

import json
import signal
import sys
from pathlib import Path
from types import FrameType
from typing import Never, cast

from hook_utils import RUNTIME, locked, optional, run

AUDIO = Path(__file__).resolve().parent.parent / "audio"
VOLUME = {
    "idle-warning": 100,
    "battery-low": 100,
    "battery-critical": 100,
    "battery-full": 100,
    "mic-active": 75,
    "camera-active": 75,
    "screen-capture": 75,
    "charger-connected": 50,
    "charger-at-limit": 50,
    "charger-disconnected": 50,
    "wifi-connected": 50,
    "wifi-disconnected": 50,
    "internet-lost": 50,
    "internet-restored": 50,
    "download-complete": 50,
    "build-complete": 50,
}
PA_UNITY = 65536


type Levels = tuple[int, ...]


def fields(obj: object) -> dict[str, object]:
    if not isinstance(obj, dict):
        raise TypeError("Expected a pactl JSON object")
    return cast(dict[str, object], obj)


def levels(sink: object) -> Levels:
    channels: list[int] = []
    for channel in fields(fields(sink).get("volume")).values():
        value = fields(channel).get("value")
        if type(value) is not int or value < 0:
            raise ValueError("Invalid channel volume")
        channels.append(value)
    if not channels:
        raise ValueError("No audio channels")
    return tuple(channels)


def speaker_snapshot(name: str) -> tuple[bool, Levels] | None:
    """A missing or unrecognized route must never cause a volume boost."""
    if name.startswith("bluez"):
        return None
    sinks = cast(object, json.loads(run("pactl", "--format=json", "list", "sinks")))
    if not isinstance(sinks, list):
        return None
    for item in cast(list[object], sinks):
        sink = fields(item)
        if sink.get("name") != name:
            continue
        active, ports, muted = (
            sink.get("active_port"),
            sink.get("ports"),
            sink.get("mute"),
        )
        if (
            not isinstance(active, str)
            or not isinstance(ports, list)
            or not isinstance(muted, bool)
        ):
            return None
        for entry in cast(list[object], ports):
            port = fields(entry)
            if port.get("name") == active and port.get("type") == "Speaker":
                return muted, levels(sink)
    return None


def restore(name: str, muted: bool, saved: Levels, target: int) -> None:
    if muted:
        optional("pactl", "set-sink-mute", name, "1")
    # A manual change during playback takes precedence over the saved volume.
    try:
        current = levels(
            json.loads(run("pactl", "--format=json", "get-sink-volume", name))
        )
    except (OSError, TypeError, ValueError) as error:
        print(f"Cannot verify speaker volume: {error}", file=sys.stderr)
        return
    if current == (target,) * len(saved):
        optional("pactl", "set-sink-volume", name, *map(str, saved))


def play(clip: str) -> None:
    if clip not in VOLUME:
        raise ValueError("Unknown warning")
    if clip == "idle-warning":
        optional(
            "notify-send",
            "-a",
            "IdleWarning",
            "-u",
            "critical",
            "-e",
            "-t",
            "15000",
            "Komputer akan mati otomatis dalam 5 menit",
            "Gerakkan mouse atau tekan tombol untuk membatalkan.",
            timeout=3,
        )
    path = AUDIO / f"{clip}.wav"
    if not path.is_file():
        raise FileNotFoundError(f"Missing warning: {path.name}")

    # Never snapshot another announcement's temporary volume.
    with locked(RUNTIME / "noctalia-warning.lock", 8):
        name = optional("pactl", "get-default-sink")
        player = ["pw-play", "--media-role", "Notification"]
        if name:
            player.extend(["--target", name])
        try:
            snapshot = speaker_snapshot(name) if name else None
        except (OSError, TypeError, ValueError) as error:
            print(f"Using system volume: {error}", file=sys.stderr)
            snapshot = None
        if snapshot is None or not name:
            run(*player, path, timeout=8)
            return

        muted, saved = snapshot
        target = PA_UNITY * VOLUME[clip] // 100
        try:
            run("pactl", "set-sink-volume", name, str(target))
            if muted:
                run("pactl", "set-sink-mute", name, "0")
            run(*player, "--volume", "1.0", path, timeout=8)
        finally:
            restore(name, muted, saved, target)


def interrupt(signum: int, frame: FrameType | None) -> Never:
    # Unwind the playback finally block on session shutdown as well as Ctrl+C.
    raise SystemExit(128 + signum)


if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in VOLUME:
        sys.exit(2)
    signal.signal(signal.SIGTERM, interrupt)
    signal.signal(signal.SIGHUP, interrupt)
    try:
        play(sys.argv[1])
    except OSError as error:
        sys.exit(str(error))
