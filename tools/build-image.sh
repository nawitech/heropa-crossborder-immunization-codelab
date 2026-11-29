#!/usr/bin/env bash
#
# Builds the workspace image from a copy of the app and pushes it to the
# private registry, so the lab VM can pull it. The app code is not published,
# so it cannot be built anywhere else.
#
#   ./tools/build-image.sh            build for linux/amd64 and push
#   LOCAL=1 ./tools/build-image.sh    build for this machine, no push, tag :local
#
# Settings, all optional:
#   APP_DIR          the app checkout. Default ../player-reference
#   WORKSPACE_IMAGE  the image name. Default ghcr.io/nawitech/crossborder-codelab-workspace:latest
#
# To push, sign in first with a token that has write:packages:
#   echo "$TOKEN" | docker login ghcr.io -u YOUR_GITHUB_NAME --password-stdin
#
# The Heropa VM is x86. On an Apple Silicon Mac, turn on "Use Rosetta for
# x86_64/amd64 emulation" in Docker Desktop settings first, or the build is
# very slow.

set -euo pipefail

cd "$(dirname "$0")/.."
APP_DIR="${APP_DIR:-../player-reference}"
IMAGE="${WORKSPACE_IMAGE:-ghcr.io/nawitech/crossborder-codelab-workspace:latest}"

[ -d "$APP_DIR/shared" ] || { echo "The app is not at $APP_DIR. Set APP_DIR to the player-reference folder."; exit 1; }
command -v rsync >/dev/null || { echo "rsync is needed."; exit 1; }

echo "Copying the app from $APP_DIR into player-local/ (build output left out)"
rm -rf player-local
mkdir -p player-local/player-reference
rsync -a \
    --exclude '.git' --exclude 'build' --exclude '.gradle' --exclude '.kotlin' \
    --exclude 'node_modules' --exclude 'kotlin-js-store' --exclude '.idea' \
    --exclude '*.iml' --exclude 'local.properties' --exclude '.vscode' \
    "$APP_DIR"/ player-local/player-reference/

if [ "${LOCAL:-}" = "1" ]; then
    echo "Building crossborder-codelab-workspace:local for this machine"
    docker build -t crossborder-codelab-workspace:local -f workspace/Dockerfile .
    echo "Done. Run the lab with WORKSPACE_IMAGE=crossborder-codelab-workspace:local in .env"
else
    echo "Building $IMAGE for linux/amd64 and pushing it"
    docker buildx build --platform linux/amd64 -t "$IMAGE" -f workspace/Dockerfile --push .
    echo "Done. The package is private. Pull it on the VM with a read:packages token."
fi
