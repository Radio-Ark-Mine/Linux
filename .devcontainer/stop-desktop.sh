#!/usr/bin/env bash
set -Eeuo pipefail

LOG_DIR="${HOME}/.local/state/linux-desktop"

# Stop only the noVNC proxy started by this project.
if [[ -f "${LOG_DIR}/websockify.pid" ]]; then
  pid="$(cat "${LOG_DIR}/websockify.pid" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    kill "$pid" || true
  fi
  rm -f "${LOG_DIR}/websockify.pid"
fi

# Stop the VNC display :1, leaving other processes untouched.
if pgrep -f '[X]tigervnc :1' >/dev/null 2>&1; then
  tigervncserver -kill :1 || true
fi

echo "Linux desktop services stopped."
