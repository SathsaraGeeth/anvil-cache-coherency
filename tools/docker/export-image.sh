#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_TAG="${IMAGE_TAG:-memory-subsystem-tools:local}"
OUTPUT="${1:-$SCRIPT_DIR/memory-subsystem-tools-linux-amd64.tar.gz}"

docker image inspect "$IMAGE_TAG" >/dev/null
docker save "$IMAGE_TAG" | gzip > "$OUTPUT"
echo "Wrote $OUTPUT"
