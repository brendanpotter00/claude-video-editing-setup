#!/usr/bin/env python3
"""A waiting line for heavy work, so two films in this folder never fight over the computer.

  scripts/lane.sh pics|video|3d|voice COMMAND ...     runs COMMAND as soon as a place is free: 3 for pictures, 2 for video, 1 for 3D, 1 for voice

The film kit and the voice tools do this by themselves; never put it in front of them. The locks lie in scripts/.lanes/ and are only
held while something runs: a program that is stopped or crashes gives its place back."""
import contextlib, fcntl, signal, subprocess, sys, time
from pathlib import Path

PLACES = dict(pics=3, video=2, voice=1)
PLACES["3d"] = 1
LOCKS = Path(__file__).resolve().parent / ".lanes"


@contextlib.contextmanager
def turn(lane):
    """with turn("voice"): ...    waits until a place is free and keeps it until the end"""
    LOCKS.mkdir(exist_ok=True)
    files, t, told, mine = [open(LOCKS / f"{lane}-{i}", "a") for i in range(PLACES[lane])], time.time(), False, None
    while mine is None:
        for f in files:
            try:
                fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
                mine = f
                break
            except BlockingIOError:
                pass
        else:
            if not told and time.time() - t > 2:
                told = True
                print(f"waiting for a free place ({lane}) ..", file=sys.stderr, flush=True)
            time.sleep(0.3)
    try:
        yield
    finally:
        for f in files:
            f.close()


if __name__ == "__main__":
    if len(sys.argv) < 3 or sys.argv[1] not in PLACES:
        sys.exit(__doc__)
    with turn(sys.argv[1]):
        p = subprocess.Popen(sys.argv[2:])
        for s in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP):
            signal.signal(s, lambda n, _: p.send_signal(n))
        sys.exit(p.wait())
