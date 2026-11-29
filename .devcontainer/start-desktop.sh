#!/usr/bin/env bash
set -euo pipefail

# Start the desktop session supplied by the base image.
if command -v gp-vncsession >/dev/null 2>&1; then
  exec gp-vncsession
fi

printf 'ERROR: gp-vncsession was not found in this container image.\n' >&2
printf 'Check that gitpod/workspace-full-vnc is available and the image build succeeded.\n' >&2
exit 127
