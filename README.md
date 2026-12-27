<p align="center">
  <a href="README.md">English</a> |
  <a href="README-fa.md">فارسی</a>
</p>

> **Mobile landscape layout:** XFCE now applies a persistent compact layout at session startup: standard 96-DPI rendering, 24 px desktop icons, a 26 px top panel, a 42 px bottom launcher dock, and smaller GTK fonts. The 1280×720 geometry and audio pipeline are unchanged.

# Ubuntu 24.04 XFCE Cloud Desktop


A lightweight Ubuntu 24.04 LTS development environment for GitHub Codespaces, with an XFCE desktop accessible in a browser through TigerVNC, noVNC, and websockify. It also includes Firefox and common Python, Node.js, and C/C++ development tools.

> The VNC server listens on localhost only. Codespaces forwards the noVNC web port (`6080`), which is configured as **private** by default.

## Features

- Ubuntu 24.04 LTS using the official Dev Containers base image.
- XFCE desktop running on a TigerVNC virtual display.
- Browser access through noVNC and websockify.
- Firefox, Python 3, pip, venv, Node.js, npm, Git, GCC, G++, Make, CMake, and common utilities.
- Private-by-default Codespaces port forwarding.
- Landscape-first desktop geometry with a configurable startup resolution.
- Optional noVNC remote resizing (`resize=remote`) where the browser and TigerVNC RandR support it.
- Scripts for starting, stopping, and changing desktop resolution.
- Full desktop audio capture through a PulseAudio virtual sink, FFmpeg Opus encoding, and a private browser audio player on port `6090`.

## Architecture overview

```text
Browser (phone / tablet / laptop)
        |
        | HTTPS / WebSocket through Codespaces port forwarding
        v
noVNC web client + websockify :6080
        |
        | VNC over loopback only
        v
TigerVNC :5901 -> X display :1 -> XFCE session
                                  |             |
                                  +-- apps      +--> PulseAudio virtual sink
                                                      |
                                                      v
                                             FFmpeg Opus audio :6090
                                                      |
                                                      v
                                             Phone / browser speaker
```

The browser never connects directly to the VNC port. `websockify` is the WebSocket-to-TCP bridge. The Codespaces forwarded port is private by default; keep it private unless you intentionally need broader access.

## Requirements

- A GitHub account with access to GitHub Codespaces.
- A modern browser. On phones, landscape orientation is recommended.
- Docker is useful for local Dev Container builds, but is not required when using GitHub Codespaces.
- Internet access during the image build so APT can install packages.

## Repository structure

```text
Linux/
├── .devcontainer/
│   ├── devcontainer.json
│   ├── audio-server.js
│   ├── audio.html
│   ├── audio-control.js
│   ├── create-python-project.sh
│   ├── serve-python.sh
│   ├── start-desktop.sh
│   ├── stop-desktop.sh
│   └── set-resolution.sh
├── .gitignore
├── Dockerfile
├── README.md
└── README-fa.md
```

## GitHub Codespaces setup

1. Push or fork this repository to GitHub.
2. Open the repository and choose **Code → Codespaces → Create codespace**.
3. Codespaces reads `.devcontainer/devcontainer.json` and builds the image from `Dockerfile`.
4. After the container starts, `postStartCommand` runs `.devcontainer/start-desktop.sh`.
5. Open the **Ports** tab and find port `6080` for the desktop. It is private by default.
6. Find port `6090` named **Linux Desktop Audio Player** and open it. Tap **Start audio** once to satisfy the browser's playback permission. Keep the audio tab open while using the desktop.
7. If needed, open the desktop URL and append `/vnc.html?resize=remote&autoconnect=true`.

If the desktop does not start automatically, run:

```bash
.devcontainer/start-desktop.sh
```

To rebuild after changing the Dockerfile or installed packages, use **Codespaces: Rebuild Container** from the Command Palette. Changes to shell scripts and documentation do not normally require a rebuild.

## Installation and build instructions

### In GitHub Codespaces

No separate Docker Compose file or VPS is required. The Dev Container definition builds the image directly.

### Local Docker build (optional)

From the repository root:

```bash
docker build -t linux-xfce-codespace .
```

To use the image in a local Dev Container, open the folder in VS Code with the Dev Containers extension. A local container run also needs a forwarded browser port and a suitable user/session configuration; the Codespaces workflow is the primary supported path.

## Desktop startup and shutdown

Start or repair the desktop services:

```bash
.devcontainer/start-desktop.sh
```

Stop only this project's websockify and TigerVNC desktop:

```bash
.devcontainer/stop-desktop.sh
```

Useful diagnostics:

```bash
pgrep -a Xtigervnc
pgrep -a websockify
ss -lntp | grep -E ':(5901|6080)\b'
cat ~/.local/state/linux-desktop/vnc-start.log
cat ~/.local/state/linux-desktop/novnc.log
```

The default display is `:1`; its VNC port is `5901`. The web client listens on `6080`. The audio player listens on `6090` and streams the default PulseAudio sink as 48 kHz stereo Opus (64 kbps by default).

## Connect with noVNC

1. In Codespaces, open **Ports**.
2. Open the private forwarded URL for port `6080`.
3. If noVNC does not connect automatically, select **Connect**.
4. For browser-driven remote resizing, use this path:

```text
/vnc.html?resize=remote&autoconnect=true
```

noVNC may also provide local scaling options in its settings. Local scaling changes how the remote image is fitted in the browser; it does not necessarily change the virtual display's actual resolution.

## Browser audio (all Linux applications)

The project creates a PulseAudio virtual sink named `linux_audio` before XFCE starts and makes it the default output. Audio from applications using the default PulseAudio output is captured by FFmpeg, encoded as stereo Opus at 48 kHz (64 kbps by default), and streamed over HTTP to the browser. The audio path is separate from VNC because standard VNC/noVNC transports screen updates and input, not desktop sound.

1. Open the desktop on port `6080`. A floating **Enable Audio** link is added to the noVNC page.
2. Tap **Enable Audio** to open the private audio player on port `6090` (or open it directly from **Ports**).
3. Tap **Start audio**. Browsers require a user gesture before starting audible playback.
4. Use the **Open Linux desktop** link or keep the port `6080` desktop tab open separately.
5. Adjust volume with the player controls. Tap **Stop audio** to end the stream.

Configuration defaults:
- `AUDIO_PORT=6090`
- `AUDIO_SINK=linux_audio`
- `AUDIO_BITRATE=64000` (64 kbps; change to `96000` or `128000` for higher music quality)

The audio port must remain **Private** in Codespaces. Do not expose it publicly. The player uses the browser's native Ogg/Opus decoder; no browser extension is required. Playback may pause if Android suspends the browser tab or the Codespace stops. If audio does not start, check `~/.local/state/linux-desktop/pulseaudio.log`, `audio-server.log`, and `ss -lntp | grep 6090`.

## Mobile usage

- Rotate the phone to landscape before opening the desktop. The virtual display is configured in landscape; a website cannot reliably force the physical phone orientation across browsers.
- Use the browser's full-screen mode for more workspace.
- Use pinch zoom or browser zoom when supported; noVNC scaling settings can help fit the desktop.
- Tap once to focus a window, then use the on-screen keyboard or a connected keyboard.
- A Bluetooth keyboard and mouse can improve usability.
- If the remote desktop looks too small, choose a lower landscape geometry such as `854x480` or `960x540`.
- Some mobile browsers reserve screen space for browser controls, so the effective viewport can change while scrolling or entering full-screen mode.

## Desktop and tablet usage

Use the browser at a comfortable window size. noVNC's local scaling can fit the remote image to the browser. When remote resizing is supported, `resize=remote` can request a display size that follows the browser viewport. If that is unavailable, choose a fixed geometry using the resolution script below.

## Landscape orientation and aspect ratio

The project rejects portrait and square values in the manual resolution helper. The default is `1280x720` (16:9). Other 16:9 choices include `640x360`, `854x480`, `960x540`, `1600x900`, and `1920x1080`. `1366x768` is a common near-16:9 desktop mode.

The physical browser viewport is not controlled by the Linux container. A phone may still be held in portrait; in that case, noVNC scales the landscape desktop into the available browser area. The project does not claim to force device orientation.

## Resolution configuration

Set the startup geometry in `.devcontainer/devcontainer.json` under `containerEnv.DESKTOP_GEOMETRY`, or override it in the terminal:

```bash
DESKTOP_GEOMETRY=960x540 .devcontainer/start-desktop.sh
```

Change the running desktop without rebuilding the Codespace:

```bash
.devcontainer/set-resolution.sh 854x480
.devcontainer/set-resolution.sh 1280x720
```

The helper restarts this project's VNC and noVNC processes. Choose only landscape sizes (`WIDTH > HEIGHT`). To use a persistent custom default, update `DESKTOP_GEOMETRY` in `devcontainer.json`.

### Automatic resizing and limitations

noVNC's `resize=remote` asks the server to resize its virtual display to match the browser viewport. This depends on the noVNC version, browser behavior, TigerVNC RandR support, and the available display modes. It may not work in every browser or Codespaces session. The startup geometry remains the fallback. No guarantee is made that every requested mode is available in every runtime.

The following landscape geometries are configuration targets, not claims of successful runtime testing in every environment:

| Resolution | Aspect ratio | Notes |
|---|---:|---|
| `640x360` | 16:9 | Small mobile fallback |
| `854x480` | 16:9 | Mobile |
| `960x540` | 16:9 | Mobile / tablet |
| `1280x720` | 16:9 | Default |
| `1366x768` | ~16:9 | Common laptop mode |
| `1600x900` | 16:9 | Large desktop |
| `1920x1080` | 16:9 | Full HD; higher resource use |

## Python development

Python 3, pip, venv, and development headers are installed. Ubuntu may restrict global pip installs (PEP 668); use a virtual environment:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install requests
```

Create a small HTTP project:

```bash
.devcontainer/create-python-project.sh my-python-app
cd my-python-app
source .venv/bin/activate
python app.py
```

The example listens on port `8000`. Open the forwarded port from the Codespaces **Ports** tab.

Serve the current directory:

```bash
.devcontainer/serve-python.sh 8000
```

## Node.js development

Node.js and npm are installed from the Ubuntu 24.04 package repositories:

```bash
node --version
npm --version
mkdir my-node-app && cd my-node-app
npm init -y
```

For development servers, bind to `0.0.0.0` so Codespaces can forward the port. For example:

```bash
npm run dev -- --host 0.0.0.0
```

Open the matching port in the **Ports** tab.

## C and C++ development

GCC, G++, Make, CMake, and pkg-config are installed:

```bash
gcc --version
g++ --version
cmake --version
make --version
```

Compile a C++ source file:

```bash
g++ -std=c++17 -Wall -Wextra main.cpp -o app
./app
```

## Firefox

Launch Firefox from the XFCE menu or terminal:

```bash
firefox
```

If Firefox reports a sandbox or display error, confirm that the desktop session is running and that `echo "$DISPLAY"` reports `:1`. Do not run the browser as root.

## Port forwarding

| Port | Service | Default visibility |
|---:|---|---|
| `6080` | noVNC browser client | Private |
| `6090` | Linux desktop audio player / Opus stream | Private |
| `5901` | TigerVNC | Not forwarded; localhost only |
| `8000` | Python example / HTTP server | Private when forwarded |
| `3000` | Node.js development app | Private when forwarded |
| `5000` | Flask app | Private when forwarded |
| `8001` | FastAPI app | Private when forwarded |

Ports `6080` and `6090` are used for the desktop and its audio player. Application ports are included as convenient defaults and can be changed in `.devcontainer/devcontainer.json`. Do not forward port `5901` publicly.

## Useful Linux commands

```bash
cat /etc/os-release       # OS version
free -h                   # memory
df -h                     # disk usage
uname -a                  # kernel and architecture
echo "$DISPLAY"           # X display
xrandr                    # display modes
ps aux                    # processes
ss -lntp                  # listening TCP ports
git status
```

## Troubleshooting

### Port 6080 is missing

- Run `.devcontainer/start-desktop.sh`.
- Check the Codespaces **Ports** tab and confirm that `6080` is forwarded.
- Inspect `~/.local/state/linux-desktop/novnc.log`.
- Confirm the port is private and accessible to your signed-in GitHub session.

### noVNC loads but cannot connect

- Confirm TigerVNC is listening on `127.0.0.1:5901`:

```bash
ss -lntp | grep 5901
```

- Inspect `vnc-start.log` and `novnc.log`.
- Restart the desktop with `.devcontainer/stop-desktop.sh` followed by `.devcontainer/start-desktop.sh`.

### Black screen or XFCE session exits

- Inspect `~/.vnc/*.log` and `~/.local/state/linux-desktop/vnc-start.log`.
- Check that `dbus-run-session`, `startxfce4`, and `xfce4-session` are installed.
- Ensure the session is running as the non-root `vscode` user.

### Requested resolution is not applied

- Check `xrandr` inside the desktop session.
- Use `.devcontainer/set-resolution.sh WIDTHxHEIGHT`.
- Try the default `1280x720`.
- `resize=remote` depends on RandR support and is not guaranteed by every browser/server combination.

### Desktop audio is silent

- Open the private forwarded port `6090` and tap **Start audio**.
- Confirm PulseAudio is running with `pactl info`.
- Confirm the virtual sink and monitor exist:

```bash
pactl list short sinks
pactl list short sources | grep monitor
```

- Check `~/.local/state/linux-desktop/pulseaudio.log` and `audio-server.log`.
- Confirm the audio service listens on port `6090`:

```bash
ss -lntp | grep 6090
```

- If the audio service did not start, run `.devcontainer/start-desktop.sh` again. If Dockerfile packages changed, rebuild the Codespace container.

### Firefox does not open

- Confirm the desktop is connected and `DISPLAY=:1`.
- Run `firefox` from an XFCE terminal and read any error output.
- Do not use `sudo firefox`.

### Docker build fails

- Check APT/network availability and the package repository output.
- Rebuild after transient repository failures.
- Confirm the host can pull `mcr.microsoft.com/devcontainers/base:ubuntu-24.04` and access Mozilla's package repository.

### Python pip reports externally-managed-environment

Create and activate a venv as shown in the Python section instead of installing packages into system Python.

## Security recommendations

- Keep Codespaces port `6080` private.
- Do not expose or forward VNC port `5901`.
- The VNC server uses `-localhost yes`; the no-password VNC mode is therefore intended only for the loopback connection from websockify inside the container.
- Do not change VNC to listen on `0.0.0.0` or make the noVNC port public unless you have added a suitable authentication and access-control layer.
- Store secrets in Codespaces Secrets or another secret manager, not in Git.
- Do not run development tools or Firefox as root.

## Known limitations

- GitHub Codespaces is a managed development environment, not a permanent VPS; it can stop due to inactivity, policy, or quota.
- Browser viewport dimensions and device orientation are controlled by the browser/device, not by the container.
- Automatic remote resizing is conditional on noVNC, TigerVNC RandR, and browser support.
- The listed resolutions are documented configuration targets; availability must be checked in the actual Codespace.
- Firefox and desktop performance depend on the Codespace machine size and network latency.
- This repository does not include Docker Compose, a separate VPS, or a paid remote-desktop service.

## Updating the project

1. Commit or back up your workspace changes.
2. Pull the latest repository changes:

```bash
git pull
```

3. If `Dockerfile` or installed packages changed, run **Codespaces: Rebuild Container**.
4. If only scripts or Markdown changed, pull the changes and run the startup script again if needed:

```bash
.devcontainer/start-desktop.sh
```

## License

No license has been specified for this project.
