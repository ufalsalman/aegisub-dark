#!/bin/bash
set -euo pipefail
SECONDS=0
build_summary() {
    local code=$? elapsed=$SECONDS status=Succeeded duration
    if (( code != 0 )); then status="Failed (exit code $code)"; fi
    printf -v duration '%02d:%02d:%02d' "$((elapsed / 3600))" "$((elapsed / 60 % 60))" "$((elapsed % 60))"
    printf '\nLinux build summary\nStatus: %s\nTotal build time: %s\n' "$status" "$duration"
    if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then
        printf '## Linux build summary\n\n- Status: %s\n- Total build time: `%s`\n' \
            "$status" "$duration" >> "$GITHUB_STEP_SUMMARY" || echo 'Could not write GitHub summary.' >&2
    fi
    exit "$code"
}
trap build_summary EXIT

repo=$(cd "$(dirname "$0")/../.." && pwd)
out=${OUT:-$(dirname "$repo")/build}
mkdir -p "$out"
docker run --rm --platform linux/amd64 -e JOBS="${JOBS:-4}" \
    -v "$repo:/ws/aegisub-dark" -v "$out:/ws/build" -w /ws/aegisub-dark ubuntu:22.04 \
    bash -ec 'for task in deps media compile package; do bash packages/linux/$task.sh; done'
