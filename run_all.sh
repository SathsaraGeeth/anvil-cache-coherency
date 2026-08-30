#!/usr/bin/env bash
# Run every open-source regression supported by this repository.
# UVM/DSim is intentionally excluded because DSim is proprietary.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

if [[ -z "${OSS_CAD_BIN:-}" ]]; then
    if command -v sby >/dev/null 2>&1; then
        OSS_CAD_BIN="$(dirname "$(command -v sby)")"
    else
        echo "error: set OSS_CAD_BIN to the directory containing sby" >&2
        exit 2
    fi
fi

if [[ ! -x "$OSS_CAD_BIN/sby" ]]; then
    echo "error: SymbiYosys not found at $OSS_CAD_BIN/sby" >&2
    exit 2
fi
if [[ ! -x tools/docker/vendor/anvil/anvil ]]; then
    echo "error: missing tools/docker/vendor/anvil/anvil; run git lfs pull" >&2
    exit 2
fi

run_simulation() {
    local implementation="$1"
    echo
    echo "== Simulation regression: ${implementation} =="
    make -C verification/simulation clean
    SIM_REGRESSION=1 make -C verification/simulation \
        RTL_IMPL="$implementation" \
        ANVIL="$ROOT/tools/docker/vendor/anvil/anvil"
}

formal() {
    make -C verification/formal/cache \
        FORMAL_TOOL=yosys OSS_CAD_BIN="$OSS_CAD_BIN" "$@"
}

expect_failure() {
    local description="$1"
    shift
    echo
    echo "== Expected counterexample: ${description} =="
    if "$@"; then
        echo "error: ${description} unexpectedly passed" >&2
        exit 1
    fi
    echo "Expected failure observed: ${description}"
}

run_formal_pair() {
    local target="$1"
    local fault_flag="$2"
    echo
    echo "== SymbiYosys: ${target}, correct RTL =="
    formal "$target" "${fault_flag}=0"
    expect_failure "${target}, injected fault" \
        formal "$target" "${fault_flag}=1"
}

echo
echo "== SymbiYosys BMC safety suite =="
run_formal_pair muexc BREAK_MUEXC_CACHE_REQ
run_formal_pair scoreboard BREAK_SCOREBOARD_SAME_LINE
run_formal_pair exclusive_owner BREAK_EXCLUSIVE_OWNER
run_formal_pair ack_match BREAK_SNOOP_ACK_MATCH
run_formal_pair stability BREAK_STALLED_OUTPUT_STABILITY
run_formal_pair writable_state BREAK_WRITABLE_STATE_CHECK
run_formal_pair transient_state BREAK_TRANSIENT_STATE_STABILITY
run_formal_pair latest_write BREAK_LATEST_COHERENT_WRITE
run_formal_pair latest_write_anvil BREAK_LATEST_WRITE_ANVIL

echo
echo "== SymbiYosys k-induction suite =="
formal induction

echo
echo "== SymbiYosys bounded Property 8 suite =="
formal fairness_bounded PROOF_BACKEND=bmc BREAK_FAIRNESS=0
formal fairness_bounded PROOF_BACKEND=bmc BREAK_FAIRNESS=1
formal fairness_bounded PROOF_BACKEND=kind BREAK_FAIRNESS=0
formal fairness_bounded PROOF_BACKEND=pdr BREAK_FAIRNESS=0

echo
echo "== SymbiYosys reachability covers =="
formal reachability

run_simulation rtl
run_simulation anvil

cat <<'EOF'

PASS: SymbiYosys BMC, k-induction, bounded Property 8, and reachability runs completed.
PASS: SystemVerilog and Anvil simulation regressions completed.
NOTE: Unbounded Properties 8--10 remain HWC-only temporal/liveness checks.
EOF
