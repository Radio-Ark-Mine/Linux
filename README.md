# Linux Cloud Desktop for GitHub Codespaces

A phone-friendly Codespaces setup using the original `gitpod/workspace-full-vnc` base image, with common desktop/browser dependencies added. It exposes **noVNC on port 6080** for browser-based access.

## Files

- `.devcontainer.json` — Codespaces build configuration and port forwarding.
- `Dockerfile` — installs additional desktop compatibility packages.
- `.devcontainer/start-desktop.sh` — launches the desktop session through `gp-vncsession`.

## Create the Codespace

1. Upload these files to the root of your repository on the `main` branch. Keep the `.devcontainer` folder and its `start-desktop.sh` file intact.
2. Open the repository on GitHub.
3. Tap **Code → Codespaces → Create codespace on main**.
4. Wait for the Codespace to finish building and start.
5. In the Codespaces terminal, run:

   ```bash
   bash .devcontainer/start-desktop.sh
   ```

6. Open the **Ports** tab, wait for port `6080` to appear, then open its forwarded URL in your phone's browser. If GitHub asks, set the port visibility to **Private** and sign in.

## Firefox (optional)

The base image may not include Firefox. On Ubuntu/Debian-based versions, try:

```bash
sudo apt-get update && sudo apt-get install -y firefox
```

If the distribution routes Firefox through Snap or the package is unavailable, follow the distribution's current Firefox installation method.

## Troubleshooting

- **Port 6080 is not listed:** run the desktop start script again and check the terminal output.
- **Black desktop:** wait a little, refresh the forwarded 6080 page, then restart the desktop session. Avoid launching multiple `gp-vncsession` instances at once.
- **Codespace rebuild:** a rebuild reinstalls packages from the Dockerfile. Files created outside the repository or persistent workspace may not survive a rebuild.
- **Codespace stopped:** resume it from the repository's Codespaces menu; do not create a new one unless necessary.

## Notes

- This is a cloud workspace, not a permanent VPS. Codespaces may stop based on usage and account limits.
- Keep the forwarded port private unless you have a specific reason to make it public.
- Never store passwords, tokens, or private keys in this repository.
