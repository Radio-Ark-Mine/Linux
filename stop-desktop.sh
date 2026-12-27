#!/usr/bin/env bash
set -Eeuo pipefail

DISPLAY_NUM="${DISPLAY_NUM:-:1}"
NOVNC_PORT="${NOVNC_PORT:-6080}"
STATE_DIR="${XDG_STATE_HOME:-${HOME}/.local/state}/linux-desktop"

[[ "$DISPLAY_NUM" =~ ^:[0-9]+$ ]] || {
  echo "[desktop] ERROR: DISPLAY_NUM must look like :1 (got: ${DISPLAY_NUM})." >&2
  exit 2
}

DISPLAY_ID=$((10#${DISPLAY_NUM#:}))
(( DISPLAY_ID >= 0 && DISPLAY_ID <= 99 )) || {
  echo "[desktop] ERROR: DISPLAY_NUM display number must be between :0 and :99." >&2
  exit 2
}
VNC_PORT=$((5900 + DISPLAY_ID))

stop_pid() {
  local pid_file="$1"
  local process_name="$2"
  local pid=""

  [[ -f "$pid_file" ]] || return 0
  pid="$(cat "$pid_file" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null \
     && ps -p "$pid" -o args= 2>/dev/null | grep -q "$process_name"; then
    kill "$pid" 2>/dev/null || true
    for _ in {1..20}; do
      kill -0 "$pid" 2>/dev/null || break
      sleep 0.1
    done
    if kill -0 "$pid" 2>/dev/null; then
      kill -9 "$pid" 2>/dev/null || true
    fi
  fi
  rm -f "$pid_file"
}

if [[ -f "${STATE_DIR}/websockify.pid" ]]; then
  stop_pid "${STATE_DIR}/websockify.pid" "[w]ebsockify"
fi

if [[ -f "${STATE_DIR}/audio-server.pid" ]]; then
  stop_pid "${STATE_DIR}/audio-server.pid" "[a]udio-server.js"
fi

if command -v tigervncserver >/dev/null 2>&1; then
  if timeout 1 bash -c "</dev/tcp/127.0.0.1/${VNC_PORT}" 2>/dev/null; then
    tigervncserver -kill "$DISPLAY_NUM" || {
      echo "[desktop] Warning: TigerVNC did not confirm shutdown for ${DISPLAY_NUM}." >&2
      exit 1
    }
  fi
fi

# Stop PulseAudio only when this project recorded that it started it.
if [[ -f "${STATE_DIR}/pulseaudio.pid" ]] && command -v pulseaudio >/dev/null 2>&1; then
  rm -f "${STATE_DIR}/pulseaudio.pid"
  pulseaudio --kill >/dev/null 2>&1 || true
fi

echo "[desktop] Desktop and audio services stopped."
