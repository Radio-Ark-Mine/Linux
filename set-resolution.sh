#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $# -ne 1 || ! "$1" =~ ^[1-9][0-9]{2,3}x[1-9][0-9]{2,3}$ ]]; then
  echo "Usage: $0 WIDTHxHEIGHT (example: $0 1280x720)" >&2
  exit 2
fi
width="${1%x*}"
height="${1#*x}"
if (( width <= height )); then
  echo "Error: portrait/square modes are not accepted; choose landscape (WIDTH > HEIGHT)." >&2
  exit 2
fi
export DESKTOP_GEOMETRY="$1"

# Restarting the desktop closes its terminals. When run from inside the desktop,
# continue in a detached session so the start step is not killed with the terminal.
display_num="${DISPLAY_NUM:-:1}"
current_display="${DISPLAY:-}"
if [[ "${current_display%.0}" == "$display_num" && -z "${RESOLUTION_DETACHED:-}" ]]; then
  log_dir="${XDG_STATE_HOME:-${HOME}/.local/state}/linux-desktop"
  mkdir -p "$log_dir"
  echo "[desktop] The desktop will restart now; reconnect in a few seconds. Log: ${log_dir}/set-resolution.log"
  RESOLUTION_DETACHED=1 setsid nohup "$0" "$1" >"${log_dir}/set-resolution.log" 2>&1 </dev/null &
  exit 0
fi
"$(dirname "$0")/stop-desktop.sh"
"$(dirname "$0")/start-desktop.sh"
echo "[desktop] Resolution request applied: ${DESKTOP_GEOMETRY}"
