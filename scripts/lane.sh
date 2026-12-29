#!/usr/bin/env bash
# scripts/lane.sh pics|video|3d|voice COMMAND ...    Runs COMMAND as soon as a place is free. What and why: scripts/lane.py
R="$(cd "$(dirname "$0")/.." && pwd)"
exec "$R/tools/voice/.venv/bin/python" "$R/scripts/lane.py" "$@"
