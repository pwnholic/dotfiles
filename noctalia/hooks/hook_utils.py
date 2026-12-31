"""Shared helpers for short-lived Noctalia hooks."""

import fcntl
import os
import subprocess
import sys
import time
from collections.abc import Generator
from contextlib import contextmanager
from pathlib import Path

RUNTIME = Path(os.environ.get("XDG_RUNTIME_DIR") or f"/run/user/{os.getuid()}")


def run(*args: str | Path, timeout: float = 2) -> str:
    """Run fixed argv without a shell. Raise OSError on failure or timeout."""
    try:
        result = subprocess.run(
            args, check=True, stdout=subprocess.PIPE, timeout=timeout
        )
    except subprocess.TimeoutExpired as error:
        raise TimeoutError(f"{args[0]} timed out after {timeout}s") from error
    except subprocess.CalledProcessError as error:
        raise OSError(f"{args[0]} exited with status {error.returncode}") from error
    return result.stdout.decode(errors="replace").strip()


def optional(*args: str | Path, timeout: float = 2) -> str | None:
    """Report a nonessential failure without blocking the next action."""
    try:
        return run(*args, timeout=timeout)
    except OSError as error:
        print(error, file=sys.stderr)
        return None


@contextmanager
def locked(path: Path, timeout: float) -> Generator[None]:
    """Serialize competing hooks; wait only if another instance owns the lock."""
    with path.open("ab") as handle:
        deadline = time.monotonic() + timeout
        while True:
            try:
                fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
                break
            except BlockingIOError:
                remaining = deadline - time.monotonic()
                if remaining <= 0:
                    raise TimeoutError(f"Timed out waiting for {path.name}") from None
                time.sleep(min(0.1, remaining))
        yield
