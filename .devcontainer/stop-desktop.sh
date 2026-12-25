#!/usr/bin/env bash
set -Eeuo pipefail

DISPLAY_NUM="${DISPLAY_NUM:-:1}"
NOVNC_PORT="${NOVNC_PORT:-6080}"
STATE_DIR="${XDG_STATE_HOME:-${HOME}/.local/state}/linux-desktop"
DISPLAY_ID="${DISPLAY_NUM#:}"
VNC_PORT=$((5900 + DISPLAY_ID))

if [[ -f "${STATE_DIR}/websockify.pid" ]]; then
  pid="$(cat "${STATE_DIR}/websockify.pid" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    kill "$pid" 2>/dev/null || true
    for _ in {1..10}; do kill -0 "$pid" 2>/dev/null || break; sleep 0.2; done
    kill -0 "$pid" 2>/dev/null && kill -9 "$pid" 2>/dev/null || true
  fi
  rm -f "${STATE_DIR}/websockify.pid"
fi

if [[ -f "${STATE_DIR}/audio-server.pid" ]]; then
  audio_pid="$(cat "${STATE_DIR}/audio-server.pid" 2>/dev/null || true)"
  if [[ "$audio_pid" =~ ^[0-9]+$ ]] && kill -0 "$audio_pid" 2>/dev/null; then
    kill "$audio_pid" 2>/dev/null || true
    for _ in {1..10}; do kill -0 "$audio_pid" 2>/dev/null || break; sleep 0.2; done
    kill -0 "$audio_pid" 2>/dev/null && kill -9 "$audio_pid" 2>/dev/null || true
  fi
  rm -f "${STATE_DIR}/audio-server.pid"
fi

if command -v tigervncserver >/dev/null 2>&1; then
  if timeout 1 bash -c "</dev/tcp/127.0.0.1/${VNC_PORT}" 2>/dev/null; then
    tigervncserver -kill "$DISPLAY_NUM" || {
      echo "[desktop] Warning: TigerVNC did not confirm shutdown for ${DISPLAY_NUM}." >&2
      exit 1
    }
  fi
fi

# Stop the per-user PulseAudio daemon started by this project, if available.
if command -v pulseaudio >/dev/null 2>&1; then
  pulseaudio --kill >/dev/null 2>&1 || true
fi

echo "[desktop] Desktop and audio services stopped."
