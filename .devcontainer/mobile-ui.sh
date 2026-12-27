#!/usr/bin/env bash
# Compact XFCE layout for phone screens. Runs inside the XFCE session (autostart).
# Applied once, so later manual changes are kept. To re-apply, delete the marker file.
set -uo pipefail

STATE_DIR="${XDG_STATE_HOME:-${HOME}/.local/state}/linux-desktop"
MARKER="${STATE_DIR}/mobile-ui-v1.done"
[[ -f "$MARKER" ]] && exit 0
command -v xfconf-query >/dev/null 2>&1 || exit 0

# Wait until the panel has created its configuration.
for _ in $(seq 1 30); do
  xfconf-query -c xfce4-panel -p /panels >/dev/null 2>&1 && break
  sleep 1
done
xfconf-query -c xfce4-panel -p /panels >/dev/null 2>&1 || exit 1

failed=0
put() { # channel property type value
  xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4" || failed=1
}

# Top panel (panel-1) and bottom dock (panel-2)
put xfce4-panel /panels/panel-1/size uint 24
put xfce4-panel /panels/panel-1/icon-size uint 16
if xfconf-query -c xfce4-panel -p /panels/panel-2/size >/dev/null 2>&1; then
  put xfce4-panel /panels/panel-2/size uint 34
  put xfce4-panel /panels/panel-2/icon-size uint 0
fi

# Desktop icons and labels
put xfce4-desktop /desktop-icons/icon-size uint 32
put xfce4-desktop /desktop-icons/use-custom-font-size bool true
put xfce4-desktop /desktop-icons/font-size double 9

# Fonts, scaling and window titles
put xsettings /Gtk/FontName string "Sans 9"
put xsettings /Xft/DPI int 96
put xsettings /Gdk/WindowScalingFactor int 1
put xfwm4 /general/title_font string "Sans Bold 9"

(( failed == 0 )) || exit 1
mkdir -p "$STATE_DIR" && touch "$MARKER"
