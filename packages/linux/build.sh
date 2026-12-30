#!/bin/bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
out=${OUT:-$(dirname "$repo")/build}
mkdir -p "$out"
docker run --rm --platform linux/amd64 -e JOBS="${JOBS:-4}" \
    -v "$repo:/ws/aegisub-dark" -v "$out:/ws/build" -w /ws/aegisub-dark ubuntu:22.04 \
    bash -ec 'for task in deps media compile package; do bash packages/linux/$task.sh; done'
