#!/usr/bin/env bash
set -Eeuo pipefail

DISPLAY_NUM="${DISPLAY_NUM:-:1}"
VNC_PORT="${VNC_PORT:-5901}"
NOVNC_PORT="${NOVNC_PORT:-6080}"
GEOMETRY="${DESKTOP_GEOMETRY:-1280x720}"
NOVNC_ROOT="${NOVNC_ROOT:-/usr/share/novnc}"
LOG_DIR="${HOME}/.local/state/linux-desktop"
mkdir -p "${HOME}/.vnc" "${LOG_DIR}"

log() { printf '[desktop] %s\n' "$*"; }
fail() { log "ERROR: $*"; exit 1; }

for cmd in tigervncserver websockify xrandr; do
  command -v "$cmd" >/dev/null 2>&1 || fail "$cmd is not installed."
done
[[ -d "$NOVNC_ROOT" ]] || fail "noVNC files not found at $NOVNC_ROOT."

cat > "${HOME}/.vnc/xstartup" <<'XSTART'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
exec dbus-run-session -- startxfce4
XSTART
chmod 700 "${HOME}/.vnc/xstartup"

# Start VNC only if display :1 is not already running.
if ! pgrep -f '[X]tigervnc :1' >/dev/null 2>&1; then
  log "Starting TigerVNC on ${DISPLAY_NUM} (${GEOMETRY})..."
  tigervncserver "${DISPLAY_NUM}" \
    -localhost yes \
    -geometry "${GEOMETRY}" \
    -depth 24 \
    -SecurityTypes None \
    -xstartup "${HOME}/.vnc/xstartup" \
    > "${LOG_DIR}/vnc-start.log" 2>&1 || {
      cat "${LOG_DIR}/vnc-start.log"
      fail "TigerVNC could not start."
    }
else
  log "TigerVNC is already running."
fi

# Wait for the VNC TCP listener.
ready=0
for _ in $(seq 1 20); do
  if timeout 1 bash -c "</dev/tcp/127.0.0.1/${VNC_PORT}" 2>/dev/null; then
    ready=1
    break
  fi
  sleep 1
done
[[ "$ready" -eq 1 ]] || {
  cat "${LOG_DIR}/vnc-start.log" 2>/dev/null || true
  fail "VNC port ${VNC_PORT} did not become ready."
}

# Apply the requested mode if the VNC output supports it.
DISPLAY="${DISPLAY_NUM}" xrandr --output VNC-0 --mode "${GEOMETRY}" \
  >/dev/null 2>&1 || log "Could not apply ${GEOMETRY}; keeping the current VNC mode."

# Start noVNC/websockify once.
if ! pgrep -f '[w]ebsockify.*6080' >/dev/null 2>&1; then
  log "Starting noVNC on port ${NOVNC_PORT}..."
  nohup websockify --web="${NOVNC_ROOT}" "${NOVNC_PORT}" \
    "127.0.0.1:${VNC_PORT}" \
    > "${LOG_DIR}/novnc.log" 2>&1 </dev/null &
  echo "$!" > "${LOG_DIR}/websockify.pid"
else
  log "noVNC is already running."
fi

sleep 2
if ! timeout 1 bash -c "</dev/tcp/127.0.0.1/${NOVNC_PORT}" 2>/dev/null; then
  cat "${LOG_DIR}/novnc.log" 2>/dev/null || true
  fail "noVNC port ${NOVNC_PORT} did not become ready."
fi

log "Desktop is ready."
log "Resolution requested: ${GEOMETRY}"
log "Open forwarded Codespaces port ${NOVNC_PORT} in your browser."
log "Firefox can be launched with: firefox"
