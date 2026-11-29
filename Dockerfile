# Base image used by the original codespaces-vnc project.
# It supplies the VNC desktop/session tooling; this layer adds common desktop dependencies.
FROM gitpod/workspace-full-vnc


USER root

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    wget \
    git \
    dbus-x11 \
    xauth \
    xvfb \
    libgtk-3-0 \
    libnss3 \
    libxss1 \
    libasound2 \
    libxtst6 \
    fonts-liberation \
    fonts-dejavu \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# Codespaces expects the regular workspace user; keep runtime non-root.
USER vscode
WORKDIR /workspaces
