#!/usr/bin/python3 -B
"""One GLib event loop for NetworkManager, PipeWire and local file events."""

import ctypes
import os
import stat
import struct
import sys
from importlib import import_module
from pathlib import Path
from typing import Protocol, cast

# PyGObject generates these modules at runtime from the installed typelibs.
gi = import_module("gi")
gi.require_version("Wp", "0.5")
gi.require_version("NM", "1.0")
NM = import_module("gi.repository.NM")
Wp = import_module("gi.repository.Wp")
Gio = import_module("gi.repository.Gio")
GLib = import_module("gi.repository.GLib")
GLibUnix = import_module("gi.repository.GLibUnix")
GObject = import_module("gi.repository.GObject")

PLAYER = str(Path(__file__).with_name("play_warning.py"))
LARGE_FILE = 100 * 1024 * 1024


class NetworkDevice(Protocol):
    def get_device_type(self) -> int: ...
    def get_state(self) -> int: ...
    def connect(self, signal: str, callback: object) -> int: ...


class NetworkProxy(Protocol):
    def get_devices(self) -> list[NetworkDevice]: ...
    def get_connectivity(self) -> int: ...
    def connect(self, signal: str, callback: object) -> int: ...


class Node(Protocol):
    def get_state(self) -> tuple[int, str | None]: ...
    def connect(self, signal: str, callback: object, data: str) -> int: ...


def announce(clip: str) -> None:
    # Never send file names, application names or other event data to the player.
    try:
        Gio.Subprocess.new([PLAYER, clip], Gio.SubprocessFlags.NONE)
    except GLib.Error as error:
        print(f"Cannot play {clip}: {error.message}", file=sys.stderr)


class Transition:
    """Announce only stable changes; cancel the pending timer on reversal."""

    def __init__(
        self, start: str, stop: str | None = None, delay: float = 0.5, reset: int = 5
    ) -> None:
        self.active = False
        self.start = start
        self.stop = stop
        self.delay = delay
        self.reset = reset
        self.timer: int | None = None

    def update(self, active: bool) -> None:
        if active == self.active:
            if self.timer is not None:
                GLib.source_remove(self.timer)
                self.timer = None
        elif self.timer is None:
            seconds = self.delay if active else self.reset
            self.timer = GLib.timeout_add(int(seconds * 1000), self.commit, active)

    def commit(self, active: bool) -> bool:
        self.timer = None
        self.active = active
        clip = self.start if active else self.stop
        if clip:
            announce(clip)
        return GLib.SOURCE_REMOVE


def watch_network() -> NetworkProxy:
    # Association and internet reachability are separate NetworkManager events.
    client = cast(NetworkProxy, NM.Client.new(None))
    offline = Transition("internet-lost", "internet-restored", delay=30, reset=10)
    wifi = Transition("wifi-connected", "wifi-disconnected", delay=1, reset=3)

    def connected() -> bool:
        return any(
            device.get_device_type() == NM.DeviceType.WIFI
            and device.get_state() == NM.DeviceState.ACTIVATED
            for device in client.get_devices()
        )

    def update_wifi(*_: object) -> None:
        wifi.update(connected())

    def added(manager: NetworkProxy, device: NetworkDevice) -> None:
        if device.get_device_type() == NM.DeviceType.WIFI:
            device.connect("notify::state", update_wifi)
            update_wifi()

    def connectivity(*_: object) -> None:
        state = client.get_connectivity()
        if state == NM.ConnectivityState.UNKNOWN:
            offline.update(offline.active)
        else:
            offline.update(state != NM.ConnectivityState.FULL)

    # Establish a baseline silently, including when the listener is restarted.
    wifi.active = connected()
    for device in client.get_devices():
        added(client, device)
    client.connect("device-added", added)
    client.connect("device-removed", update_wifi)
    client.connect("notify::connectivity", connectivity)
    connectivity()
    return client


def capture_kind(media_class: str, role: str, api: str, name: str) -> str | None:
    # Observe sources, not input streams: audio visualizers read sink monitors.
    if media_class == "Audio/Source":
        return "mic-active"
    if media_class in ("Video/Source", "Stream/Output/Video"):
        if role == "Camera" or api in ("v4l2", "libcamera"):
            return "camera-active"
        if role in ("Screen", "ScreenCast") or any(
            hint in name.lower()
            for hint in ("portal", "screencast", "screen-cast", "screen-share")
        ):
            return "screen-capture"
    return None


class Capture:
    def __init__(self) -> None:
        self.sources: dict[str, set[object]] = {
            clip: set() for clip in ("mic-active", "camera-active", "screen-capture")
        }
        self.alerts = {clip: Transition(clip) for clip in self.sources}

    def update(self, clip: str, source: object, running: bool) -> None:
        sources = self.sources[clip]
        if running:
            sources.add(source)
        else:
            sources.discard(source)
        self.alerts[clip].update(bool(sources))

    def added(self, manager: object, node: Node) -> None:
        def prop(key: str) -> str:
            return Wp.PipewireObject.get_property(node, key) or ""

        clip = capture_kind(
            prop("media.class"),
            prop("media.role"),
            prop("device.api"),
            prop("node.name"),
        )
        if not clip:
            return
        node.connect("state-changed", self.state, clip)
        self.update(clip, node, node.get_state()[0] == Wp.NodeState.RUNNING)

    def state(self, node: Node, old_state: int, new_state: int, clip: str) -> None:
        self.update(clip, node, new_state == Wp.NodeState.RUNNING)

    def removed(self, manager: object, node: Node) -> None:
        for clip in self.sources:
            if node in self.sources[clip]:
                self.update(clip, node, False)

    def disconnected(self, *_: object) -> None:
        for clip, sources in self.sources.items():
            for source in tuple(sources):
                if isinstance(source, Wp.Node):
                    self.update(clip, source, False)
        # Keep network and download events running while PipeWire restarts.
        GLib.timeout_add_seconds(10, self.watch)

    def watch(self) -> bool:
        self.core = Wp.Core.new(None, None, None)
        self.manager = Wp.ObjectManager.new()
        self.manager.add_interest_full(Wp.ObjectInterest.new_type(Wp.Node))
        self.manager.request_object_features(
            Wp.Node, Wp.ProxyFeatures.PIPEWIRE_OBJECT_FEATURE_INFO
        )
        self.manager.connect("object-added", self.added)
        self.manager.connect("object-removed", self.removed)
        if not self.core.connect():
            print("PipeWire unavailable; will reconnect", file=sys.stderr)
            self.disconnected()
            return GLib.SOURCE_REMOVE
        GObject.Object.connect(self.core, "disconnected", self.disconnected)
        self.core.install_object_manager(self.manager)
        return GLib.SOURCE_REMOVE


# A narrow inotify mask avoids waking Python on every block of a download.
CLOSE_WRITE, CLOSE_READ, OPEN = 0x08, 0x10, 0x20
MOVED_FROM, MOVED_TO, DELETE = 0x40, 0x80, 0x200
EVENT = struct.Struct("iIII")
TEMP_SUFFIXES = (".part", ".crdownload", ".download")


class Files:
    def __init__(self, capture: Capture) -> None:
        self.capture = capture
        self.downloads = Path(
            GLib.get_user_special_dir(GLib.UserDirectory.DIRECTORY_DOWNLOAD)
            or Path.home() / "Downloads"
        )
        self.camera_timers: dict[int, int] = {}
        self.last_file: tuple[int, int] | None = None
        self.rename: int | None = None
        self.directory: int = -1

    def download(self, name: str, mask: int, cookie: int) -> None:
        if mask & MOVED_FROM:
            self.rename = cookie if name.endswith(TEMP_SUFFIXES) else None
            return
        if mask & MOVED_TO and cookie != self.rename:
            return
        if mask & DELETE:
            if not name.endswith(".aria2"):
                return
            name = name.removesuffix(".aria2")
        if name.startswith(".") or name.endswith((*TEMP_SUFFIXES, ".aria2", ".tmp")):
            return
        path = self.downloads / name
        try:
            info = path.lstat()
            if (
                not stat.S_ISREG(info.st_mode)
                or info.st_size < LARGE_FILE
                or path.with_name(name + ".aria2").exists()
            ):
                return
        except OSError:  # Already moved or removed by the browser.
            return
        key = (info.st_ino, info.st_mtime_ns)
        if key != self.last_file:
            self.last_file = key
            announce("download-complete")

    def camera(self, wd: int, mask: int) -> None:
        # Ignore short V4L2 capability probes. Never open the camera ourselves.
        if mask & OPEN:
            if wd not in self.camera_timers:
                self.camera_timers[wd] = GLib.timeout_add(3000, self.camera_open, wd)
        else:
            timer = self.camera_timers.pop(wd, None)
            if timer is not None:
                GLib.source_remove(timer)
            self.capture.update("camera-active", wd, False)

    def camera_open(self, wd: int) -> bool:
        self.camera_timers.pop(wd, None)
        self.capture.update("camera-active", wd, True)
        return GLib.SOURCE_REMOVE

    def read(self, fd: int, condition: int) -> bool:
        try:
            data = os.read(fd, 65536)
        except BlockingIOError:
            return GLib.SOURCE_CONTINUE
        except OSError as error:
            print(f"File events unavailable: {error.strerror}", file=sys.stderr)
            return GLib.SOURCE_REMOVE
        offset = 0
        while offset < len(data):
            wd, mask, cookie, size = cast(
                tuple[int, int, int, int], EVENT.unpack_from(data, offset)
            )
            offset += EVENT.size
            if wd == self.directory and size:
                name = os.fsdecode(data[offset : offset + size].split(b"\0", 1)[0])
                self.download(name, mask, cookie)
            elif wd >= 0 and mask & (OPEN | CLOSE_WRITE | CLOSE_READ):
                self.camera(wd, mask)
            offset += size
        return GLib.SOURCE_CONTINUE

    def watch(self) -> int:
        libc = ctypes.CDLL(None, use_errno=True)
        fd = libc.inotify_init1(os.O_CLOEXEC | os.O_NONBLOCK)
        if fd < 0:
            raise OSError(ctypes.get_errno(), "inotify unavailable")
        self.directory = libc.inotify_add_watch(
            fd,
            os.fsencode(self.downloads),
            CLOSE_WRITE | MOVED_FROM | MOVED_TO | DELETE,
        )
        if self.directory < 0:
            print("Downloads folder unavailable", file=sys.stderr)
        for device in Path("/sys/class/video4linux").glob("video*"):
            try:
                if (device / "index").read_text().strip() != "0":
                    continue
            except OSError:
                continue  # Unplugged during discovery.
            wd = libc.inotify_add_watch(
                fd, os.fsencode("/dev/" + device.name), OPEN | CLOSE_WRITE | CLOSE_READ
            )
            if wd < 0:
                print(f"Cannot monitor {device.name}", file=sys.stderr)
        GLibUnix.fd_add_full(GLib.PRIORITY_DEFAULT, fd, GLib.IOCondition.IN, self.read)
        return fd


def main() -> None:
    loop = GLib.MainLoop()
    Wp.init(Wp.InitFlags.PIPEWIRE)
    capture = Capture()
    capture.watch()
    try:
        # Retain the D-Bus proxy until the loop exits.
        network = watch_network()
    except GLib.Error as error:
        print(f"Network events unavailable: {error.message}", file=sys.stderr)
        network = None
    try:
        fd = Files(capture).watch()
    except OSError as error:
        print(f"File events unavailable: {error.strerror}", file=sys.stderr)
        fd = None
    try:
        loop.run()
    finally:
        if fd is not None:
            os.close(fd)
        del network


if __name__ == "__main__":
    sys.exit(main())
