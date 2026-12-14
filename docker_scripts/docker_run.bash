#!/usr/bin/env bash
set -e

IMAGE_NAME="bfmc-simulator"
# Set a different container name to try a new GPU configuration alongside an existing container.
CONTAINER_NAME="${BFMC_CONTAINER_NAME:-bfmc_sim}"
GPU_MODE="${BFMC_GPU:-auto}"

# Resolve the workspace mount relative to this script.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"

case "$GPU_MODE" in
    auto|software|nvidia) ;;
    *) echo "BFMC_GPU must be auto, software or nvidia." >&2; exit 2 ;;
esac

# Allow container applications to use the host X server when xhost is available.
if command -v xhost &> /dev/null; then
    xhost +local:docker > /dev/null 2>&1 || true
fi

# Open a shell in a running container or restart a stopped one with its saved settings.
if [ "$(docker ps -q -f name=^/${CONTAINER_NAME}$)" ]; then
    echo "=== Opening a shell in the running container '$CONTAINER_NAME' ==="
    docker exec -it "$CONTAINER_NAME" bash

elif [ "$(docker ps -aq -f status=exited -f name=^/${CONTAINER_NAME}$)" ]; then
    echo "=== Restarting container '$CONTAINER_NAME'... ==="
    docker start -ai "$CONTAINER_NAME"

else
    # GPU options are applied only when Docker creates the container.
    case "$GPU_MODE" in
        nvidia)
            # OpenGL and X11 support require the NVIDIA Container Toolkit on the host.
            GPU_ARGS=(--gpus all --env NVIDIA_DRIVER_CAPABILITIES=graphics,display,utility)
            RENDERER="NVIDIA"
            ;;
        auto)
            if [ -d /dev/dri ]; then
                GPU_ARGS=(--device=/dev/dri:/dev/dri)
                RENDERER="GPU via /dev/dri"
            else
                GPU_ARGS=(--env LIBGL_ALWAYS_SOFTWARE=true)
                RENDERER="software rendering"
            fi
            ;;
        software)
            GPU_ARGS=(--env LIBGL_ALWAYS_SOFTWARE=true)
            RENDERER="software rendering"
            ;;
    esac
    # Share the host network for ROS, the X11 socket for GUI apps, and the workspace for live edits.
    docker run -it --name "$CONTAINER_NAME" \
        --net=host \
        "${GPU_ARGS[@]}" \
        --add-host="$(hostname):127.0.0.1" \
        --env="DISPLAY" \
        --env="QT_X11_NO_MITSHM=1" \
        --volume="/tmp/.X11-unix:/tmp/.X11-unix:rw" \
        --volume="$REPO_DIR:/root/Simulator" \
        "$IMAGE_NAME"
fi


echo "=== Container '$CONTAINER_NAME' exited. ==="
