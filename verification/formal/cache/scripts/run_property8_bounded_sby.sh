#!/usr/bin/env bash
# Run the N=8 bounded-service safety strengthening of Property 8.
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root_dir"

oss_cad_bin="${OSS_CAD_BIN:?set OSS_CAD_BIN to the OSS CAD Suite bin directory}"
sby_bin="${SBY:-$oss_cad_bin/sby}"
if [[ ! -x "$sby_bin" ]]; then
    echo "error: SymbiYosys not found at $sby_bin" >&2
    exit 2
fi

mkdir -p reports/hwc reports/sby

backend="${1:-all}"

run_pass() {
    local report="$1" workdir="$2" config="$3" task="${4:-}"
    if [[ -n "$task" ]]; then
        PATH="$oss_cad_bin:$PATH" "$sby_bin" -f -d "$workdir" "$config" "$task" >"$report" 2>&1
    else
        PATH="$oss_cad_bin:$PATH" "$sby_bin" -f -d "$workdir" "$config" >"$report" 2>&1
    fi
    cat "$report"
}

run_expected_fail() {
    local report="$1" workdir="$2" config="$3" task="$4"
    set +e
    PATH="$oss_cad_bin:$PATH" "$sby_bin" -f -d "$workdir" "$config" "$task" >"$report" 2>&1
    local status=$?
    set -e
    cat "$report"
    if [[ $status -eq 0 ]]; then
        echo "error: expected bounded-fairness fault to fail" >&2
        exit 1
    fi
}

case "$backend" in
    bmc_correct)
        run_pass reports/sby/property8_bounded_bmc_correct.log \
            reports/sby/property8_bounded_bmc_correct sby/property8_bounded_bmc.sby correct
        ;;
    bmc_broken)
        run_expected_fail reports/sby/property8_bounded_bmc_broken.log \
            reports/sby/property8_bounded_bmc_broken sby/property8_bounded_bmc.sby broken
        ;;
    kind)
        run_pass reports/sby/property8_bounded_induction.log \
            reports/sby/property8_bounded_induction sby/property8_bounded_induction.sby
        ;;
    pdr)
        run_pass reports/sby/property8_bounded_abc_pdr.log \
            reports/sby/property8_bounded_abc_pdr sby/property8_bounded_abc_pdr.sby
        ;;
    all)
        "$0" bmc_correct
        "$0" bmc_broken
        "$0" kind
        "$0" pdr
        ;;
    *)
        echo "error: backend must be bmc_correct, bmc_broken, kind, pdr, or all" >&2
        exit 2
        ;;
esac
