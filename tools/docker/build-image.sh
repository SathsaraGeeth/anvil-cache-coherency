#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_TAG="${IMAGE_TAG:-memory-subsystem-tools:local}"
DOCKER_PLATFORM="${DOCKER_PLATFORM:-linux/amd64}"
OSS_CAD_SUITE_DIR="${OSS_CAD_SUITE_DIR:-}"
OSS_CAD_SUITE_ARCHIVE="${OSS_CAD_SUITE_ARCHIVE:-}"
OSS_CAD_SUITE_URL="${OSS_CAD_SUITE_URL:-https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-07-24/oss-cad-suite-linux-x64-20260724.tgz}"
OSS_CAD_SUITE_SHA256="${OSS_CAD_SUITE_SHA256:-ed363f93d6f5303c5cb8ecfb79b3f4fee7b40b958ad5f293c8c66906d5ffc14a}"
BUILD_CONTEXT="$(mktemp -d)"

cleanup() {
    rm -rf "$BUILD_CONTEXT"
}
trap cleanup EXIT

test -x "$SCRIPT_DIR/vendor/hwc/hwc"
test -x "$SCRIPT_DIR/vendor/anvil/anvil"
cp -a "$SCRIPT_DIR/." "$BUILD_CONTEXT/"

if [ -n "$OSS_CAD_SUITE_ARCHIVE" ]; then
    test -f "$OSS_CAD_SUITE_ARCHIVE"
    cp "$OSS_CAD_SUITE_ARCHIVE" "$BUILD_CONTEXT/oss-cad-suite-linux-x64.tgz"
elif [ -n "$OSS_CAD_SUITE_DIR" ]; then
    test -x "$OSS_CAD_SUITE_DIR/bin/sby"
    tar -C "$(dirname "$OSS_CAD_SUITE_DIR")" -czf \
        "$BUILD_CONTEXT/oss-cad-suite-linux-x64.tgz" "$(basename "$OSS_CAD_SUITE_DIR")"
else
    curl --fail --location --retry 3 --retry-delay 2 \
        "$OSS_CAD_SUITE_URL" -o "$BUILD_CONTEXT/oss-cad-suite-linux-x64.tgz"
fi

if [ "$OSS_CAD_SUITE_SHA256" != "skip" ]; then
    printf '%s  %s\n' "$OSS_CAD_SUITE_SHA256" \
        "$BUILD_CONTEXT/oss-cad-suite-linux-x64.tgz" | sha256sum -c -
fi

tar -tzf "$BUILD_CONTEXT/oss-cad-suite-linux-x64.tgz" \
    oss-cad-suite/bin/sby >/dev/null

if [ "${DRY_RUN:-0}" = "1" ]; then
    echo "Docker context is ready: $BUILD_CONTEXT"
    exit 0
fi

docker build --platform "$DOCKER_PLATFORM" \
    -f "$BUILD_CONTEXT/Dockerfile" -t "$IMAGE_TAG" "$BUILD_CONTEXT"
