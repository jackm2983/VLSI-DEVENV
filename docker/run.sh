#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ "$OSTYPE" == "linux-gnu"* ]]; then
  xhost +local:docker > /dev/null 2>&1 || true
fi

COMMON_DOCKER_ARGS=(
  -it --rm
  -e DISPLAY="${DISPLAY:-}"
  -e HOME=/home/ubuntu
  -v /tmp/.X11-unix:/tmp/.X11-unix
  -v "$REPO_ROOT/Makefile":/home/ubuntu/workspace/Makefile
  -v "$REPO_ROOT/README.md":/home/ubuntu/workspace/README.md
  -v "$REPO_ROOT/scripts":/home/ubuntu/workspace/scripts
  -v "$REPO_ROOT/template-vlsi-project":/home/ubuntu/workspace/template-vlsi-project
  -v "$HOME/.gitconfig":/home/ubuntu/.gitconfig:ro
  -v "$HOME/.ssh":/home/ubuntu/.ssh:ro
  --hostname vlsi-dev
  -w /home/ubuntu/workspace
  --entrypoint /bin/bash
)

VIVADO_HOST_PATH="${VIVADO_HOST_PATH:-}"
VIVADO_CONTAINER_PATH="/tools/xilinx/vivado/2024.2"

if [[ -z "$VIVADO_HOST_PATH" ]]; then
  for candidate in \
  "/mnt/c/Xilinx/Vivado/2024.2" \
  "/opt/Xilinx/Vivado/2024.2" \
  "/tools/xilinx/vivado/2024.2" \
  "/tools/Xilinx/Vivado/2024.2"
  do 
  
  if [[ -x "$candidate/bin/unwrapped/lnx64.o/vivado" ]]; then
        VIVADO_HOST_PATH="$candidate"
        break
      fi
    done
fi

if [[ -n "$VIVADO_HOST_PATH" ]]; then
  if [[ ! -d "$VIVADO_HOST_PATH" ]]; then
    echo "Error: Vivado host path '$VIVADO_HOST_PATH' was not found. Use either no Vivado installation or a Vivado 2024.2 install." >&2
    exit 1
  fi
  if [[ "$VIVADO_HOST_PATH" != *"2024.2"* ]]; then
    echo "Error: only Vivado 2024.2 is supported; '$VIVADO_HOST_PATH' is not allowed." >&2
    exit 1
  fi
  COMMON_DOCKER_ARGS+=( -v "$VIVADO_HOST_PATH:$VIVADO_CONTAINER_PATH" )
  COMMON_DOCKER_ARGS+=( -e VIVADO_PATH="$VIVADO_CONTAINER_PATH/bin/vivado" )
else
  echo "No Vivado path provided; continuing without a Vivado mount." >&2
fi

if [[ $# -gt 0 ]]; then
  docker run "${COMMON_DOCKER_ARGS[@]}" \
    vlsi-toolchain \
    -lc 'chmod 666 /home/ubuntu/workspace/template-vlsi-project/MagicAndSpice/*.mag 2>/dev/null || true; cd /home/ubuntu/workspace; exec "$@"' -- "$@"
else
  docker run "${COMMON_DOCKER_ARGS[@]}" \
    vlsi-toolchain \
    -c 'chmod 666 /home/ubuntu/workspace/template-vlsi-project/MagicAndSpice/*.mag 2>/dev/null || true; exec bash'
fi
