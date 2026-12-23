#!/usr/bin/env bash
# HACK-CAMERA X - Linux / macOS launcher
# usage: ./start.sh [--demo] [--autostart] [--no-browser] [--console-port 8443]
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v python3 >/dev/null 2>&1; then
  echo "[!] python3 was not found. Install Python 3.10+ first." >&2
  exit 1
fi
exec python3 hackcamx.py "$@"
