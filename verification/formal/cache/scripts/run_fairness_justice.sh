#!/usr/bin/env bash
# Collect the two individual Property 8 outcomes for a selected fairness fault.
set -euo pipefail

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root_dir"

hwc_bin="${HWC:-../../../tools/docker/vendor/hwc/hwc}"
if [[ ! -x "$hwc_bin" ]]; then
    echo "error: HWC not found at $hwc_bin" >&2
    exit 2
fi

mkdir -p reports
temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT
fault="${FAIRNESS_FAULT:-justice}"
case "$fault" in
    justice)
        files="$root_dir/scripts/files_fair_justice.f"
        report="reports/hwc/property8_formal_justice_broken.log"
        ;;
    fairness)
        files="$root_dir/scripts/files_fairness_broken.f"
        report="reports/hwc/property8_formal_fairness_broken_all.log"
        ;;
    *)
        echo "error: FAIRNESS_FAULT must be justice or fairness" >&2
        exit 2
        ;;
esac

: >"$report"

resolved_files="$temp_dir/files.f"
sed "s|property8_fairness|$root_dir/property8_fairness|g" "$files" >"$resolved_files"

for property in \
    cache_0_eventually_accepted \
    cache_1_eventually_accepted; do
    tcl="$temp_dir/$property.tcl"
    {
        sed \
            -e "s|scripts/files_fair.f|$resolved_files|" \
            -e '/^prove /d' scripts/run_fair.tcl
        printf 'prove %s\n' "$property"
    } >"$tcl"

    printf '\n[formal] requested property: %s\n' "$property" >>"$report"
    set +e
    "$hwc_bin" -f "$tcl" >>"$report" 2>&1
    status=$?
    set -e
    printf '[formal] command status: %s\n' "$status" >>"$report"
done

cat "$report"
