#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
IMAGE_TAG="${IMAGE_TAG:-memory-subsystem-tools:local}"

docker run --rm -v "$PROJECT_ROOT:/work" "$IMAGE_TAG" shell -lc '
    set -e
    hwc --help >/dev/null
    pono --version >/dev/null 2>&1 || test $? -eq 2
    sby --version >/dev/null
    yosys -Q -p "help read_slang" >/dev/null
    verilator --version >/dev/null
    iverilog -V >/dev/null
    python3 -c "import cocotb"
    anvil --help >/dev/null
    cd /work/rtl_anvil
    make check ANVIL=/opt/memory-tools/bin/anvil >/dev/null
    cd /work/verification/formal/cache
    make anvil_compiler_reports ANVIL=/opt/memory-tools/bin/anvil >/dev/null
    make muexc_anvil_compiler_fault ANVIL=/opt/memory-tools/bin/anvil >/dev/null
'

echo "Docker toolchain smoke test passed: $IMAGE_TAG"
