#!/usr/bin/env bash
# Run the correct SystemVerilog safety COI models using HWC's IC3/PDR backend.
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root_dir"

hwc_bin="${HWC:-../../../tools/docker/vendor/hwc/hwc}"
if [[ ! -x "$hwc_bin" ]]; then
    echo "error: HWC not found at $hwc_bin" >&2
    exit 2
fi

mkdir -p reports

selected_property="${1:-}"
found=0

# report stem|existing BMC Tcl script
checks=(
    "property1|property1_formal|scripts/run_muexc.tcl"
    "property2|property2_formal|scripts/run_scoreboard.tcl"
    "property3|property3_formal|scripts/run_exclusive_owner.tcl"
    "property4|property4_formal|scripts/run_ack_match.tcl"
    "property5a|property5_formal|scripts/run_stability.tcl"
    "property5b|property5_write_state_formal|scripts/run_writable_state.tcl"
    "property6|property6_formal|scripts/run_transient_state.tcl"
    "property7|property7_formal|scripts/run_latest_write.tcl"
)

for entry in "${checks[@]}"; do
    IFS='|' read -r property stem tcl <<<"$entry"
    if [[ -n "$selected_property" && "$property" != "$selected_property" ]]; then
        continue
    fi
    found=1
    generated_tcl="${stem}_pdr_run.tcl"
    generated_filelist="${stem}_pdr_files.f"
    log="reports/hwc/${stem}_pdr.log"

    # PDR is HWC's IC3/PDR implementation.  Preserve every property, source,
    # clock and reset setting from the existing BMC run.
    filelist="$(sed -n 's|^read_file -f scripts/||p' "$tcl")"
    cp "scripts/$filelist" "$generated_filelist"
    sed \
        -e "s|^read_file -f scripts/$filelist|read_file -f $generated_filelist|" \
        -e 's/^set_engine .*/set_engine pdr/' \
        "$tcl" >"$generated_tcl"
    echo "=== ${stem}: HWC IC3/PDR ===" | tee "$log"
    "$hwc_bin" -f "$generated_tcl" 2>&1 | tee -a "$log"
    rm -f "$generated_tcl" "$generated_filelist"
done

if [[ -n "$selected_property" && "$found" -eq 0 ]]; then
    echo "error: unknown PDR property: $selected_property" >&2
    exit 2
fi
