# Ubuntu 24.04 LTS cloud desktop and development environment for Codespaces
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

USER root
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl wget gnupg \
    xfce4 xfce4-terminal \
    tigervnc-standalone-server tigervnc-common \
    novnc websockify \
    dbus dbus-x11 x11-xserver-utils x11-utils \
    fonts-dejavu fonts-liberation \
    git nano procps iproute2 \
    python3 python3-pip python3-venv python3-dev pipx \
    build-essential gcc g++ make cmake pkg-config \
    nodejs npm \
    zip unzip jq tree file less \
    && install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL https://packages.mozilla.org/apt/repo-signing-key.gpg \
       -o /etc/apt/keyrings/packages.mozilla.org.asc \
    && chmod 0644 /etc/apt/keyrings/packages.mozilla.org.asc \
    && echo "deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main" \
       > /etc/apt/sources.list.d/mozilla.list \
    && printf 'Package: *\\nPin: origin packages.mozilla.org\\nPin-Priority: 1000\\n' \
       > /etc/apt/preferences.d/mozilla \
    && apt-get update \
    && apt-get install -y --no-install-recommends firefox \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER vscode
WORKDIR /workspaces
