# Ubuntu 24.04 LTS desktop + development tools + browser audio for GitHub Codespaces.
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

USER root
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates curl wget gnupg \
       xfce4 xfce4-terminal \
       tigervnc-standalone-server tigervnc-common \
       novnc websockify \
       dbus dbus-x11 xauth x11-xserver-utils x11-utils \
       xfonts-base libgl1-mesa-dri \
       fonts-dejavu fonts-liberation \
       git nano procps iproute2 netcat-openbsd \
       python3 python3-pip python3-venv python3-dev pipx \
       build-essential gcc g++ make cmake pkg-config \
       nodejs npm \
       pulseaudio pulseaudio-utils libasound2-plugins ffmpeg \
       zip unzip jq tree file less \
    && install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL https://packages.mozilla.org/apt/repo-signing-key.gpg \
       -o /etc/apt/keyrings/packages.mozilla.org.asc \
    && chmod 0644 /etc/apt/keyrings/packages.mozilla.org.asc \
    && printf '%s\n' \
       'deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main' \
       > /etc/apt/sources.list.d/mozilla.list \
    && printf '%s\n' \
       'Package: *' \
       'Pin: origin packages.mozilla.org' \
       'Pin-Priority: 1000' \
       > /etc/apt/preferences.d/mozilla \
    && apt-get update \
    && apt-get install -y --no-install-recommends firefox \
    && printf '%s\n' 'pcm.!default { type pulse }' 'ctl.!default { type pulse }' > /etc/asound.conf \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN install -d -o vscode -g vscode /opt/linux-audio

COPY .devcontainer/audio-server.js /opt/linux-audio/audio-server.js
COPY .devcontainer/audio.html /opt/linux-audio/audio.html
COPY .devcontainer/audio-control.js /opt/linux-audio/audio-control.js
RUN chmod 0644 /opt/linux-audio/audio-server.js /opt/linux-audio/audio.html /opt/linux-audio/audio-control.js \
    && cp /opt/linux-audio/audio-control.js /usr/share/novnc/audio-control.js \
    && sed -i 's#</body>#<script defer src="/audio-control.js"></script></body>#' /usr/share/novnc/vnc.html \
    && grep -q 'audio-control.js' /usr/share/novnc/vnc.html \
    && printf '%s\n' '<!doctype html><meta charset="utf-8"><meta http-equiv="refresh" content="0; url=vnc.html?resize=remote&amp;autoconnect=true">' \
       > /usr/share/novnc/index.html

USER vscode
WORKDIR /workspaces
