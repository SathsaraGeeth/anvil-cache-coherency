#!/usr/bin/env bash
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

selected_property="${1:-}"
found=0

# name|configuration|task|human-readable report
checks=(
    "property1|sby/property1_muexc.sby|correct|property1_formal_induction.log"
    "property2|sby/property2_scoreboard.sby|correct|property2_formal_induction.log"
    "property3|sby/property3_exclusive_owner.sby|correct|property3_formal_induction.log"
    "property4|sby/property4_ack_match.sby|correct|property4_formal_induction.log"
    "property5a|sby/property5a_stability.sby|correct|property5_formal_induction.log"
    "property5b|sby/property5b_writable_state.sby|correct|property5_write_state_formal_induction.log"
    "property6|sby/property6_transient_state.sby|correct|property6_formal_induction.log"
    "property7|sby/property7_latest_write.sby|correct|property7_formal_induction.log"
    "property7_anvil|sby/property7_anvil_correct.sby|-|property7_anvil_formal_induction.log"
)

for entry in "${checks[@]}"; do
    IFS='|' read -r name config task report <<<"$entry"
    if [[ -n "$selected_property" && "$name" != "$selected_property" ]]; then
        continue
    fi
    found=1
    temporary_config="$(mktemp "${TMPDIR:-/tmp}/${name}_induction.XXXXXX.sby")"
    trap 'rm -f "$temporary_config"' EXIT

    # SymbiYosys mode=prove runs both the finite base case and inductive step.
    sed 's/^mode bmc$/mode prove/' "$config" >"$temporary_config"
    echo "=== ${name}: SymbiYosys k-induction ===" | tee "reports/sby/$report"
    command=(PATH="$oss_cad_bin:$PATH" "$sby_bin" -f -d "reports/sby/${name}_induction" "$temporary_config")
    if [[ "$task" != "-" ]]; then
        command+=("$task")
    fi
    env "${command[@]}" 2>&1 | tee -a "reports/sby/$report"
    rm -f "$temporary_config"
    trap - EXIT
done

if [[ -n "$selected_property" && "$found" -eq 0 ]]; then
    echo "error: unknown induction property: $selected_property" >&2
    exit 2
fi
