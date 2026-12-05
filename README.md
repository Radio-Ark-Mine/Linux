# Ubuntu XFCE Cloud Desktop for GitHub Codespaces

A phone-accessible Ubuntu 24.04 LTS desktop for GitHub Codespaces. It uses XFCE, TigerVNC and noVNC, with the desktop exposed through the private forwarded port **6080**.

## Included

- Ubuntu 24.04 LTS base image
- XFCE desktop and XFCE Terminal
- Firefox from Mozilla's official APT repository (not Ubuntu's Snap transition package)
- TigerVNC server, bound to localhost
- noVNC + websockify on port 6080
- Default desktop resolution: 1280×720 (landscape)
- Start and stop scripts

## Repository layout

```text
.
├── .devcontainer/
│   ├── devcontainer.json
│   ├── start-desktop.sh
│   └── stop-desktop.sh
├── Dockerfile
└── README.md
```

The configuration uses the standard `.devcontainer/devcontainer.json` location. The old root-level `.devcontainer.json` is intentionally not used.

## Install / migrate

1. Back up or commit any important files in the current repository.
2. Replace the repository files with this project structure.
3. Commit and push the changes to GitHub.
4. In Codespaces, run **Rebuild Container**. A rebuild replaces the container image and reinstalls packages; it does not delete committed repository files.
5. Wait for the rebuild to finish.

## Start the desktop

In the Codespaces terminal:

```bash
bash .devcontainer/start-desktop.sh
```

Open the **Ports** tab and open forwarded port **6080**. Keep its visibility **Private**. The VNC server itself listens only on localhost and is not exposed as a forwarded port.

To launch Firefox inside XFCE:

```bash
firefox
```

## Stop the desktop services

```bash
bash .devcontainer/stop-desktop.sh
```

This stops the VNC display `:1` and the noVNC proxy started by this project. It does not stop the Codespace.

## Change resolution

The default is `1280x720`. To use another mode for the current start, for example:

```bash
DESKTOP_GEOMETRY=1600x900 bash .devcontainer/start-desktop.sh
```

The requested mode must be supported by the VNC server.

## Troubleshooting

### Port 6080 does not appear

Run the start script again and inspect:

```bash
cat ~/.local/state/linux-desktop/novnc.log
cat ~/.local/state/linux-desktop/vnc-start.log
```

### Desktop is black or XFCE did not start

Inspect the VNC log and restart the desktop:

```bash
cat ~/.local/state/linux-desktop/vnc-start.log
bash .devcontainer/stop-desktop.sh
bash .devcontainer/start-desktop.sh
```

### Firefox does not launch

Check:

```bash
firefox --version
```

### Important persistence note

Commit important project files to GitHub. Codespaces container-local changes and installed packages can be lost when a container is rebuilt or deleted. Stopping and resuming the same Codespace normally preserves its workspace and container state, but Codespaces is not a permanent VPS.

Keep port 6080 private. Never commit passwords, tokens, or private keys.

## Programming tools included

The image includes Python 3, pip, venv, pipx, Python development headers, Node.js/npm, GCC/G++, Make, CMake, pkg-config, Git, and common command-line utilities (zip/unzip, jq, tree, file, less).

Ubuntu 24.04 marks its system Python as externally managed. Avoid `sudo pip install` and do not force packages into the system interpreter. Create a virtual environment per project:

```bash
mkdir my-python-app && cd my-python-app
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
```

### Run a simple website from the current folder

```bash
bash .devcontainer/serve-python.sh 8000
```

This runs Python's built-in static HTTP server on `0.0.0.0:8000`. Open forwarded port **8000** in Codespaces. It serves static files; it is not a production application server.

### Create a starter Python web application

```bash
bash .devcontainer/create-python-project.sh
cd python-web-demo
source .venv/bin/activate
python app.py
```

Forward port **8000** and open its Codespaces URL. The example uses Python's standard library and needs no extra pip packages.

### Flask and FastAPI

Install framework packages inside the project's virtual environment:

```bash
python -m pip install flask
# or
python -m pip install fastapi uvicorn
```

Bind web applications to `0.0.0.0` so Codespaces port forwarding can reach them. Suggested ports in this template are 5000 for Flask and 8001 for FastAPI.
