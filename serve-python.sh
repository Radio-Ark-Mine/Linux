#!/usr/bin/env bash
set -Eeuo pipefail
PORT="${1:-8000}"
HOST="${HOST:-0.0.0.0}"
if ! [[ "$PORT" =~ ^[1-9][0-9]*$ ]] || (( PORT < 1 || PORT > 65535 )); then
  echo "Usage: $0 [port] (default: 8000)" >&2
  exit 2
fi
command -v python3 >/dev/null 2>&1 || { echo "python3 is required." >&2; exit 1; }
echo "Serving $(pwd) at http://${HOST}:${PORT}"
echo "Open forwarded port ${PORT} in the Codespaces Ports tab."
exec python3 -m http.server "$PORT" --bind "$HOST"
