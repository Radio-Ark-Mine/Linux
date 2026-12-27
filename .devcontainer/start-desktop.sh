#!/usr/bin/env bash
set -Eeuo pipefail

DISPLAY_NUM="${DISPLAY_NUM:-:1}"
NOVNC_PORT="${NOVNC_PORT:-6080}"
AUDIO_PORT="${AUDIO_PORT:-6090}"
AUDIO_SINK="${AUDIO_SINK:-linux_audio}"
AUDIO_BITRATE="${AUDIO_BITRATE:-64000}"
GEOMETRY="${DESKTOP_GEOMETRY:-1280x720}"
NOVNC_ROOT="${NOVNC_ROOT:-/usr/share/novnc}"
STATE_DIR="${XDG_STATE_HOME:-${HOME}/.local/state}/linux-desktop"
VNC_PORT=""

log() { printf '[desktop] %s\n' "$*"; }
fail() { log "ERROR: $*"; exit 1; }

[[ "$DISPLAY_NUM" =~ ^:[0-9]+$ ]] || fail "DISPLAY_NUM must look like :1 (got: ${DISPLAY_NUM})."
[[ "$GEOMETRY" =~ ^[1-9][0-9]*x[1-9][0-9]*$ ]] || fail "DESKTOP_GEOMETRY must look like 1280x720."
GEOMETRY_WIDTH="${GEOMETRY%x*}"
GEOMETRY_HEIGHT="${GEOMETRY#*x}"
(( GEOMETRY_WIDTH > GEOMETRY_HEIGHT )) || fail "Portrait and square desktop geometries are not supported; choose landscape."
[[ "$NOVNC_PORT" =~ ^[1-9][0-9]*$ ]] && (( NOVNC_PORT >= 1 && NOVNC_PORT <= 65535 )) || fail "NOVNC_PORT must be 1-65535."
[[ "$AUDIO_PORT" =~ ^[1-9][0-9]*$ ]] && (( AUDIO_PORT >= 1 && AUDIO_PORT <= 65535 )) || fail "AUDIO_PORT must be 1-65535."
[[ "$AUDIO_BITRATE" =~ ^[0-9]+$ ]] || fail "AUDIO_BITRATE must be numeric (for example 64000)."
DISPLAY_ID=$((10#${DISPLAY_NUM#:}))
(( DISPLAY_ID >= 0 && DISPLAY_ID <= 99 )) || fail "DISPLAY_NUM display number must be between :0 and :99."
(( NOVNC_PORT != AUDIO_PORT )) || fail "NOVNC_PORT and AUDIO_PORT must use different ports."
VNC_PORT=$((5900 + DISPLAY_ID))

for cmd in tigervncserver websockify xrandr dbus-run-session startxfce4 timeout; do
  command -v "$cmd" >/dev/null 2>&1 || fail "Required command '$cmd' is missing."
done
[[ -d "$NOVNC_ROOT" ]] || fail "noVNC web root not found: ${NOVNC_ROOT}"
[[ -f "${NOVNC_ROOT}/vnc.html" ]] || fail "noVNC entry point vnc.html not found in ${NOVNC_ROOT}"

mkdir -p "${HOME}/.vnc" "$STATE_DIR"
chmod 700 "${HOME}/.vnc"

# Create a virtual PulseAudio output before XFCE starts. Applications that use
# the default PulseAudio sink will then be captured by the browser audio stream.
audio_ready=0
if command -v pulseaudio >/dev/null 2>&1 && command -v pactl >/dev/null 2>&1; then
  if pactl info >/dev/null 2>&1; then
    :
  else
    if pulseaudio --start --exit-idle-time=-1 --log-target="file:${STATE_DIR}/pulseaudio.log" >/dev/null 2>&1 \
       && pactl info >/dev/null 2>&1; then
      echo "started" > "${STATE_DIR}/pulseaudio.pid"
    fi
  fi
  for _ in $(seq 1 15); do
    if pactl info >/dev/null 2>&1; then audio_ready=1; break; fi
    sleep 1
  done
  if (( audio_ready == 1 )); then
    if ! pactl list short sinks | awk -v sink="$AUDIO_SINK" '$2 == sink { found=1 } END { exit !found }'; then
      pactl load-module module-null-sink \
        "sink_name=${AUDIO_SINK}" \
        "sink_properties=device.description=Linux_Desktop_Audio" \
        >/dev/null || log "Could not create PulseAudio virtual sink."
    fi
    if pactl list short sinks | awk -v sink="$AUDIO_SINK" '$2 == sink { found=1 } END { exit !found }'; then
      pactl set-default-sink "$AUDIO_SINK" >/dev/null 2>&1 || log "Could not set the default audio sink."
      export PULSE_SINK="$AUDIO_SINK"
      export AUDIO_SINK
      log "PulseAudio virtual output is ready: ${AUDIO_SINK}"
    else
      audio_ready=0
      log "WARNING: Virtual PulseAudio sink could not be created; browser audio is disabled."
    fi
  else
    log "WARNING: PulseAudio did not start; desktop will continue without browser audio."
  fi
else
  log "WARNING: PulseAudio tools are missing; desktop will continue without browser audio."
fi

cat > "${HOME}/.vnc/xstartup" <<'XSTART'
#!/usr/bin/env bash
set -Eeuo pipefail
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS

exec dbus-run-session -- bash -c '
set -Eeuo pipefail
startxfce4 &
xfce_pid=$!

# Wait for XFCE settings daemon, then apply compact settings to the actual
# desktop and every panel discovered from xfconf (never assume panel-1/2).
for attempt in $(seq 1 90); do
  if command -v xfconf-query >/dev/null 2>&1 \
     && pgrep -x xfconfd >/dev/null 2>&1 \
     && xfconf-query -c xsettings -l >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

if command -v xfconf-query >/dev/null 2>&1 && xfconf-query -c xsettings -l >/dev/null 2>&1; then
  set_setting() {
    local channel="$1" property="$2" type="$3" value="$4"
    xfconf-query -c "$channel" -p "$property" --create -t "$type" -s "$value" >/dev/null 2>&1 || true
  }

  # Normal 96-DPI rendering; compact GTK fonts and desktop icons.
  set_setting xsettings /Xft/DPI int 98304
  set_setting xsettings /Gtk/FontName string "Sans 9"
  set_setting xsettings /Gtk/MonospaceFontName string "Monospace 9"
  set_setting xfce4-desktop /desktop-icons/icon-size int 24
  set_setting xfce4-desktop /desktop-icons/use-custom-font-size bool true
  set_setting xfce4-desktop /desktop-icons/font-size double 9

  # Discover all existing panel IDs dynamically. The same compact dimensions
  # are applied to top bars and launcher docks, regardless of their IDs.
  panel_ids="$(xfconf-query -c xfce4-panel -lv 2>/dev/null \
    | sed -nE "s#^/panels/(panel-[0-9]+)/.*#\\1#p" | sort -Vu || true)"
  if [[ -n "$panel_ids" ]]; then
    while IFS= read -r panel_id; do
      [[ -n "$panel_id" ]] || continue
      set_setting xfce4-panel "/panels/${panel_id}/size" int 36
      set_setting xfce4-panel "/panels/${panel_id}/icon-size" int 26
      set_setting xfce4-panel "/panels/${panel_id}/nrows" int 1
    done <<< "$panel_ids"
  fi
fi

wait "$xfce_pid"
'
XSTART
chmod 700 "${HOME}/.vnc/xstartup"

if ! timeout 1 bash -c "</dev/tcp/127.0.0.1/${VNC_PORT}" 2>/dev/null; then
  # A stopped Codespace can leave lock files behind that block the next start.
  lock_file="/tmp/.X${DISPLAY_ID}-lock"
  if [[ -f "$lock_file" ]]; then
    lock_pid="$(tr -cd '0-9' <"$lock_file" 2>/dev/null || true)"
    if [[ -z "$lock_pid" ]] || ! grep -qi 'vnc' <<<"$(ps -p "$lock_pid" -o comm= 2>/dev/null || true)"; then
      log "Removing stale lock files for display ${DISPLAY_NUM}."
      rm -f "$lock_file" "/tmp/.X11-unix/X${DISPLAY_ID}" \
        "${HOME}/.vnc/"*":${DISPLAY_ID}.pid" "${HOME}/.vnc/"*":${VNC_PORT}.pid" || true
    fi
  fi
  log "Starting TigerVNC display ${DISPLAY_NUM} at ${GEOMETRY}..."
  tigervncserver "$DISPLAY_NUM" \
    -localhost yes \
    -geometry "$GEOMETRY" \
    -depth 24 \
    -SecurityTypes None \
    -xstartup "${HOME}/.vnc/xstartup" \
    >"${STATE_DIR}/vnc-start.log" 2>&1 || {
      cat "${STATE_DIR}/vnc-start.log" >&2 || true
      fail "TigerVNC failed to start. See ${STATE_DIR}/vnc-start.log."
    }
else
  log "TigerVNC is already listening on 127.0.0.1:${VNC_PORT}; keeping the existing display."
fi

ready=0
for _ in $(seq 1 30); do
  if timeout 1 bash -c "</dev/tcp/127.0.0.1/${VNC_PORT}" 2>/dev/null; then ready=1; break; fi
  sleep 1
done
(( ready == 1 )) || fail "VNC did not become ready on 127.0.0.1:${VNC_PORT}."

# The virtual display remains landscape. noVNC's resize=remote setting can
# request a browser-sized RandR mode when supported by the server/browser.
DISPLAY="$DISPLAY_NUM" xrandr >/dev/null 2>&1 || log "XRandR query unavailable; retaining TigerVNC startup geometry."

if [[ -f "${STATE_DIR}/websockify.pid" ]]; then
  old_pid="$(cat "${STATE_DIR}/websockify.pid" 2>/dev/null || true)"
  if [[ "$old_pid" =~ ^[0-9]+$ ]] && kill -0 "$old_pid" 2>/dev/null \
     && ps -p "$old_pid" -o args= 2>/dev/null | grep -q '[w]ebsockify'; then
    log "Existing websockify process found (PID ${old_pid})."
  else
    rm -f "${STATE_DIR}/websockify.pid"
  fi
fi

if [[ ! -f "${STATE_DIR}/websockify.pid" ]]; then
  log "Starting noVNC/websockify on 0.0.0.0:${NOVNC_PORT} (VNC remains localhost-only)..."
  setsid nohup websockify --web="$NOVNC_ROOT" "0.0.0.0:${NOVNC_PORT}" \
    "127.0.0.1:${VNC_PORT}" >"${STATE_DIR}/novnc.log" 2>&1 </dev/null &
  echo "$!" > "${STATE_DIR}/websockify.pid"
fi

ready=0
for _ in $(seq 1 20); do
  if timeout 1 bash -c "</dev/tcp/127.0.0.1/${NOVNC_PORT}" 2>/dev/null; then ready=1; break; fi
  sleep 1
done
if (( ready != 1 )); then
  cat "${STATE_DIR}/novnc.log" >&2 2>/dev/null || true
  fail "noVNC did not become ready on port ${NOVNC_PORT}."
fi

# Start the browser audio streamer separately from the VNC/WebSocket video path.
if (( audio_ready == 1 )) && command -v ffmpeg >/dev/null 2>&1 \
   && grep -q 'libopus' <<<"$(ffmpeg -hide_banner -encoders 2>/dev/null || true)" \
   && [[ -f /opt/linux-audio/audio-server.js ]]; then
  if [[ -f "${STATE_DIR}/audio-server.pid" ]]; then
    old_audio_pid="$(cat "${STATE_DIR}/audio-server.pid" 2>/dev/null || true)"
    if [[ "$old_audio_pid" =~ ^[0-9]+$ ]] && kill -0 "$old_audio_pid" 2>/dev/null \
       && ps -p "$old_audio_pid" -o args= 2>/dev/null | grep -q '[a]udio-server.js'; then
      log "Existing audio server found (PID ${old_audio_pid})."
    else
      rm -f "${STATE_DIR}/audio-server.pid"
    fi
  fi
  if [[ ! -f "${STATE_DIR}/audio-server.pid" ]]; then
    log "Starting browser audio stream on port ${AUDIO_PORT}..."
    AUDIO_PORT="$AUDIO_PORT" AUDIO_SINK="$AUDIO_SINK" AUDIO_BITRATE="$AUDIO_BITRATE" \
      setsid nohup node /opt/linux-audio/audio-server.js \
      >"${STATE_DIR}/audio-server.log" 2>&1 </dev/null &
    echo "$!" > "${STATE_DIR}/audio-server.pid"
    audio_port_ready=0
    for _ in $(seq 1 15); do
      if timeout 1 bash -c "</dev/tcp/127.0.0.1/${AUDIO_PORT}" 2>/dev/null; then audio_port_ready=1; break; fi
      sleep 1
    done
    if (( audio_port_ready != 1 )); then
      log "WARNING: Audio server did not become ready; inspect ${STATE_DIR}/audio-server.log."
      kill "$(cat "${STATE_DIR}/audio-server.pid")" 2>/dev/null || true
      rm -f "${STATE_DIR}/audio-server.pid"
    fi
  fi
else
  log "WARNING: Audio streamer prerequisites are unavailable; video desktop remains available."
fi

log "Desktop services are ready."
log "VNC: 127.0.0.1:${VNC_PORT} (localhost only)"
log "noVNC: port ${NOVNC_PORT} (Codespaces visibility is private by default)"
log "Audio player: forwarded port ${AUDIO_PORT} (private); press Start audio in the browser."
log "Requested landscape geometry: ${GEOMETRY}"
log "Open noVNC with vnc.html?resize=remote&autoconnect=true."
