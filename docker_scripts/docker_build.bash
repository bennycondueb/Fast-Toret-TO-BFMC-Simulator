#!/usr/bin/env bash
set -e

IMAGE_NAME="bfmc-simulator"

# Resolve the build context relative to this script so it can run from any directory.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"

echo "=== 1. Checking prerequisites ==="
if ! command -v docker &> /dev/null; then
    echo "Docker is required to build the simulator image."
    exit 1
fi

if [ ! -f "$REPO_DIR/Dockerfile" ]; then
    echo "Could not find the Dockerfile in $REPO_DIR."
    exit 1
fi

# Build the runtime image. The launch script mounts the workspace separately.
echo "=== 2. Building Docker image '$IMAGE_NAME' ==="
echo "Using $REPO_DIR as the build context."
docker build -t "$IMAGE_NAME" -f "$REPO_DIR/Dockerfile" "$REPO_DIR"

# Print the launch command and the first-time Catkin build steps.
echo ""
echo "=========================================================="
echo "Build completed successfully."
echo "Run the following command to start the container."
echo ""
printf '  bash %q\n' "$SCRIPT_DIR/docker_run.bash"
echo ""
echo "The first time you enter the container, build the workspace."
echo "  catkin_make --pkg utils && catkin_make && source devel/setup.bash"
echo "=========================================================="
