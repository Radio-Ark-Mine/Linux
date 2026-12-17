#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $# -ne 1 || ! "$1" =~ ^[0-9]{3,4}x[0-9]{3,4}$ ]]; then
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
"$(dirname "$0")/stop-desktop.sh"
"$(dirname "$0")/start-desktop.sh"
echo "[desktop] Resolution request applied: ${DESKTOP_GEOMETRY}"
