#!/usr/bin/env bash
# Runs the Playwright tests inside the same Linux image that CI uses, so
# screenshots match CI. Extra arguments are passed to `playwright test`,
# e.g. `--update-snapshots` or `--project=chromium`.
set -euo pipefail

# Keep in sync with @playwright/test in package.json and the CI job.
IMAGE="mcr.microsoft.com/playwright:v1.66.0-noble"

cd "$(dirname "$0")/.."

# Create the nested mount point ourselves; otherwise Docker on Linux
# creates it as root in the host checkout.
mkdir -p node_modules

# node_modules and the Yarn cache live in Docker volumes so the Linux
# install never overwrites the host's node_modules. The container runs as
# root (needed to install Corepack), so files it writes are handed back to
# the caller afterwards.
docker run --rm --init --ipc=host \
  --platform linux/amd64 \
  -v "$PWD":/work \
  -v tak-nettsiden-node-modules:/work/node_modules \
  -v tak-nettsiden-yarn-cache:/root/.yarn/berry \
  -w /work \
  -e HOME=/root \
  -e HOST_UID="$(id -u)" \
  -e HOST_GID="$(id -g)" \
  -e YARN_INSTALL_STATE_PATH=/root/.yarn/berry/install-state.gz \
  "$IMAGE" \
  bash -c 'npm install -g --force --silent corepack && corepack enable && \
    COREPACK_ENABLE_DOWNLOAD_PROMPT=0 yarn install --immutable && \
    { yarn playwright test --reporter=line "$@"; status=$?; } ; \
    chown -R "$HOST_UID:$HOST_GID" tests test-results playwright-report 2>/dev/null; \
    exit "${status:-1}"' bash "$@"
