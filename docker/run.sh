#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ "$OSTYPE" == "linux-gnu"* ]]; then
  xhost +local:docker > /dev/null 2>&1 || true
fi

if [[ $# -gt 0 ]]; then
  docker run -it --rm \
    -e DISPLAY="${DISPLAY:-}" \
    -e HOME=/home/ubuntu \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v "$REPO_ROOT":/home/ubuntu/workspace \
    --hostname vlsi-dev \
    -w /home/ubuntu/workspace \
    --entrypoint /bin/bash \
    vlsi-toolchain \
    -lc 'chmod 666 /home/ubuntu/workspace/template-vlsi-project/MagicAndSpice/*.mag 2>/dev/null || true; cd /home/ubuntu/workspace; exec "$@"' -- "$@"
else
  docker run -it --rm \
    -e DISPLAY="${DISPLAY:-}" \
    -e HOME=/home/ubuntu \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v "$REPO_ROOT":/home/ubuntu/workspace \
    --hostname vlsi-dev \
    -w /home/ubuntu/workspace \
    --entrypoint /bin/bash \
    vlsi-toolchain \
    -c 'chmod 666 /home/ubuntu/workspace/template-vlsi-project/MagicAndSpice/*.mag 2>/dev/null || true; exec bash'
fi