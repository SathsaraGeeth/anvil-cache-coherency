# Directory formal verification

Run these commands from this directory.  <br>
Each property includes its formal run and simulator run; 
`0` is correct and `1` is injected fault.

```
cd verification/formal/cache
```

---


#### FORMAL_TOOL=yosys to choose SymbiYosys

And for each there is a suggested sequence for the
interactive simulator.  <br>
Read more `/verification/simulation/README.md`

Formal logs are written to `reports/hwc/`.

SymbiYosys reports are written to `reports/sby/`


---


## Property 1 — request mutual exclusion
BMC (HWC or SymbiYosys):
```sh
# SymbiYosys
make muexc FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_MUEXC_CACHE_REQ=0 # BMC
make muexc FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_MUEXC_CACHE_REQ=1 # BMC fault
make muexc FORMAL_TOOL=yosys PROOF_BACKEND=kind BREAK_MUEXC_CACHE_REQ=0 # k-induction

# HWC
make muexc FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_MUEXC_CACHE_REQ=0 # BMC
make muexc FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_MUEXC_CACHE_REQ=1 # BMC fault
make muexc FORMAL_TOOL=hwc PROOF_BACKEND=pdr BREAK_MUEXC_CACHE_REQ=0 # IC3/PDR
make muexc_anvil
make muexc_anvil_compiler_fault
```

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_MUEXC_CACHE_REQ=0
cd ../../simulation; make clean; make BREAK_MUEXC_CACHE_REQ=1
```
At `mem>`: `store 0 0x100 0x11 & store 1 0x200 0x22`


---

## Property 2 — unique outstanding line reservation
BMC (HWC or SymbiYosys):
```sh
# SymbiYosys
make scoreboard FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_SCOREBOARD_SAME_LINE=0 # BMC
make scoreboard FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_SCOREBOARD_SAME_LINE=1 # BMC fault
make scoreboard FORMAL_TOOL=yosys PROOF_BACKEND=kind BREAK_SCOREBOARD_SAME_LINE=0 # k-induction

# HWC
make scoreboard FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_SCOREBOARD_SAME_LINE=0 # BMC
make scoreboard FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_SCOREBOARD_SAME_LINE=1 # BMC fault
make scoreboard FORMAL_TOOL=hwc PROOF_BACKEND=pdr BREAK_SCOREBOARD_SAME_LINE=0 # IC3/PDR
make scoreboard_anvil BREAK_SCOREBOARD_SAME_LINE_ANVIL=0
make scoreboard_anvil BREAK_SCOREBOARD_SAME_LINE_ANVIL=1
```

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_SCOREBOARD_SAME_LINE=0
cd ../../simulation; make clean; make BREAK_SCOREBOARD_SAME_LINE=1
```
At `mem>`: `store 0 0x300 0x11 & store 1 0x308 0x22`

## Property 3 — exclusive owner invariant
BMC (HWC or SymbiYosys):
```sh
# SymbiYosys
make exclusive_owner FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_EXCLUSIVE_OWNER=0 # BMC
make exclusive_owner FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_EXCLUSIVE_OWNER=1 # BMC fault
make exclusive_owner FORMAL_TOOL=yosys PROOF_BACKEND=kind BREAK_EXCLUSIVE_OWNER=0 # k-induction

# HWC
make exclusive_owner FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_EXCLUSIVE_OWNER=0 # BMC
make exclusive_owner FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_EXCLUSIVE_OWNER=1 # BMC fault
make exclusive_owner FORMAL_TOOL=hwc PROOF_BACKEND=pdr BREAK_EXCLUSIVE_OWNER=0 # IC3/PDR
make exclusive_owner_alt PROOF_BACKEND=bmc BREAK_EXCLUSIVE_OWNER_ALT=0 # alternate BMC
make exclusive_owner_alt PROOF_BACKEND=bmc BREAK_EXCLUSIVE_OWNER_ALT=1 # alternate BMC fault
make exclusive_owner_anvil BREAK_EXCLUSIVE_OWNER_ANVIL=0
make exclusive_owner_anvil BREAK_EXCLUSIVE_OWNER_ANVIL=1
make exclusive_owner_anvil_compiler_fault
```

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_EXCLUSIVE_OWNER=0
cd ../../simulation; make clean; make BREAK_EXCLUSIVE_OWNER=1
```
At `mem>`: `store 0 0x0 0x11; load 1 0x0; store 0 0x0 0x22; load 1 0x0`

---

## Property 4 — matching snoop acknowledgement/order
BMC (HWC or SymbiYosys):
```sh
# SymbiYosys
make ack_match FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_SNOOP_ACK_MATCH=0 # BMC
make ack_match FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_SNOOP_ACK_MATCH=1 # BMC fault
make ack_match FORMAL_TOOL=yosys PROOF_BACKEND=kind BREAK_SNOOP_ACK_MATCH=0 # k-induction

# HWC
make ack_match FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_SNOOP_ACK_MATCH=0 # BMC
make ack_match FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_SNOOP_ACK_MATCH=1 # BMC fault
make ack_match FORMAL_TOOL=hwc PROOF_BACKEND=pdr BREAK_SNOOP_ACK_MATCH=0 # IC3/PDR
make ack_order_anvil BREAK_SNOOP_ACK_ORDER_ANVIL=0
make ack_order_anvil BREAK_SNOOP_ACK_ORDER_ANVIL=1
```

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_SNOOP_ACK_MATCH=0
cd ../../simulation; make clean; make BREAK_SNOOP_ACK_MATCH=1
```
At `mem>`: `store 0 0x100 0x11; load 1 0x100`.

## Property 5a — stalled output stability
BMC (HWC or SymbiYosys):
```sh
# SymbiYosys
make stability FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_STALLED_OUTPUT_STABILITY=0 # BMC
make stability FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_STALLED_OUTPUT_STABILITY=1 # BMC fault
make stability FORMAL_TOOL=yosys PROOF_BACKEND=kind BREAK_STALLED_OUTPUT_STABILITY=0 # k-induction

# HWC
make stability FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_STALLED_OUTPUT_STABILITY=0 # BMC
make stability FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_STALLED_OUTPUT_STABILITY=1 # BMC fault
make stability FORMAL_TOOL=hwc PROOF_BACKEND=pdr BREAK_STALLED_OUTPUT_STABILITY=0 # IC3/PDR
make stability_alt PROOF_BACKEND=bmc BREAK_STALLED_OUTPUT_STABILITY_ALT=0 # alternate BMC
make stability_alt PROOF_BACKEND=bmc BREAK_STALLED_OUTPUT_STABILITY_ALT=1 # alternate BMC fault
make stability_anvil BREAK_STALLED_OUTPUT_STABILITY_ANVIL=0
make stability_anvil BREAK_STALLED_OUTPUT_STABILITY_ANVIL=1
make stability_anvil_compiler_fault
```

Simulator: Not Available

## Property 5b — writable coherence state
BMC (HWC or SymbiYosys):
```sh
# SymbiYosys
make writable_state FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_WRITABLE_STATE_CHECK=0 # BMC
make writable_state FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_WRITABLE_STATE_CHECK=1 # BMC fault
make writable_state FORMAL_TOOL=yosys PROOF_BACKEND=kind BREAK_WRITABLE_STATE_CHECK=0 # k-induction

# HWC
make writable_state FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_WRITABLE_STATE_CHECK=0 # BMC
make writable_state FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_WRITABLE_STATE_CHECK=1 # BMC fault
make writable_state FORMAL_TOOL=hwc PROOF_BACKEND=pdr BREAK_WRITABLE_STATE_CHECK=0 # IC3/PDR
make writable_state_alt PROOF_BACKEND=bmc BREAK_WRITABLE_STATE_ALT=0 # alternate BMC
make writable_state_alt PROOF_BACKEND=bmc BREAK_WRITABLE_STATE_ALT=1 # alternate BMC fault
make writable_state_anvil BREAK_WRITABLE_STATE_ANVIL=0
make writable_state_anvil BREAK_WRITABLE_STATE_ANVIL=1
make writable_state_anvil_compiler_fault
```

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_WRITABLE_STATE_CHECK=0
cd ../../simulation; make clean; make BREAK_WRITABLE_STATE_CHECK=1
```
At `mem>`: `store 0 0x500 0x10; load 1 0x500; store 1 0x500 0x20; load 0 0x500; load 1 0x500`

## Property 6 — transient-state stability
BMC (HWC or SymbiYosys):
```sh
# SymbiYosys
make transient_state FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_TRANSIENT_STATE_STABILITY=0 # BMC
make transient_state FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_TRANSIENT_STATE_STABILITY=1 # BMC fault
make transient_state FORMAL_TOOL=yosys PROOF_BACKEND=kind BREAK_TRANSIENT_STATE_STABILITY=0 # k-induction

# HWC
make transient_state FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_TRANSIENT_STATE_STABILITY=0 # BMC
make transient_state FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_TRANSIENT_STATE_STABILITY=1 # BMC fault
make transient_state FORMAL_TOOL=hwc PROOF_BACKEND=pdr BREAK_TRANSIENT_STATE_STABILITY=0 # IC3/PDR
make transient_state_anvil BREAK_TRANSIENT_STATE_ANVIL=0
make transient_state_anvil BREAK_TRANSIENT_STATE_ANVIL=1
```

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_TRANSIENT_STATE_STABILITY=0
cd ../../simulation; make clean; make BREAK_TRANSIENT_STATE_STABILITY=1
```
At `mem>`: `store 0 0x600 0x20; store 1 0x600 0x30; load 0 0x600; load 1 0x600`

## Property 7 — latest coherent write
BMC (HWC or SymbiYosys):
```sh
# SymbiYosys
make latest_write FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_LATEST_COHERENT_WRITE=0 # BMC
make latest_write FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_LATEST_COHERENT_WRITE=1 # BMC fault
make latest_write FORMAL_TOOL=yosys PROOF_BACKEND=kind BREAK_LATEST_COHERENT_WRITE=0 # k-induction
make latest_write_anvil BREAK_LATEST_WRITE_ANVIL=0
make latest_write_anvil BREAK_LATEST_WRITE_ANVIL=1

# HWC
make latest_write FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_LATEST_COHERENT_WRITE=0 # BMC
make latest_write FORMAL_TOOL=hwc PROOF_BACKEND=bmc BREAK_LATEST_COHERENT_WRITE=1 # BMC fault
make latest_write FORMAL_TOOL=hwc PROOF_BACKEND=pdr BREAK_LATEST_COHERENT_WRITE=0 # IC3/PDR
make latest_write_alt PROOF_BACKEND=bmc BREAK_LATEST_COHERENT_WRITE_ALT=0 # alternate BMC
make latest_write_alt PROOF_BACKEND=bmc BREAK_LATEST_COHERENT_WRITE_ALT=1 # alternate BMC fault
make latest_write_anvil_compiler_fault
```

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_LATEST_COHERENT_WRITE=0
cd ../../simulation; make clean; make BREAK_LATEST_COHERENT_WRITE=1
```
At `mem>`: `store 0 0x700 0x44; load 1 0x700; load 0 0x700`

## Property 8 — request-arbitration fairness
Formal:
```sh
# SymbiYosys
make fairness_bounded FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_FAIRNESS=0 # bounded safety BMC
make fairness_bounded FORMAL_TOOL=yosys PROOF_BACKEND=bmc BREAK_FAIRNESS=1 # bounded safety BMC fault
make fairness_bounded FORMAL_TOOL=yosys PROOF_BACKEND=kind # bounded safety k-induction
make fairness_bounded FORMAL_TOOL=yosys PROOF_BACKEND=pdr # bounded safety ABC-PDR

# HWC
make fairness FORMAL_TOOL=hwc PROOF_BACKEND=liveness BREAK_FAIRNESS=0 # unbounded liveness
make fairness FORMAL_TOOL=hwc PROOF_BACKEND=liveness BREAK_FAIRNESS=1 # liveness fault
make fairness_justice PROOF_BACKEND=liveness # justice and strong fairness
make fairness_all PROOF_BACKEND=liveness # fairness fault
make fairness_anvil BREAK_FAIRNESS_ANVIL=0
make fairness_anvil BREAK_FAIRNESS_ANVIL=1
```

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_FAIRNESS=0
cd ../../simulation; make clean; make BREAK_FAIRNESS=1
```
At `mem>`: alternate `load 0 0x100 & load 1 0x200` requests under contention

## Property 9 — cacheable/uncacheable weak fairness
Formal:
```sh
# HWC
make type_fair FORMAL_TOOL=hwc PROOF_BACKEND=liveness BREAK_REQUEST_TYPE_FAIRNESS=0 # liveness
make type_fair FORMAL_TOOL=hwc PROOF_BACKEND=liveness BREAK_REQUEST_TYPE_FAIRNESS=1 # liveness fault
```
Note: FORMAL_TOOL=yosys, won't work.

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_REQUEST_TYPE_FAIRNESS=0
cd ../../simulation; make clean; make BREAK_REQUEST_TYPE_FAIRNESS=1
```
At `mem>`: mix cacheable loads/stores with the uncacheable bus-lock command.

## Property 10 — GETS/GETM response progress
Formal:
```sh
# HWC
make request_progress FORMAL_TOOL=hwc PROOF_BACKEND=liveness BREAK_REQUEST_RESPONSE_PROGRESS=0 # liveness
make request_progress FORMAL_TOOL=hwc PROOF_BACKEND=liveness BREAK_REQUEST_RESPONSE_PROGRESS=1 # liveness fault
make request_progress_anvil BREAK_REQUEST_PROGRESS_ANVIL=0
make request_progress_anvil BREAK_REQUEST_PROGRESS_ANVIL=1
```

Note: FORMAL_TOOL=yosys, won't work.

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_REQUEST_RESPONSE_PROGRESS=0
cd ../../simulation; make clean; make BREAK_REQUEST_RESPONSE_PROGRESS=1
```
At `mem>`: `load 0 0x100`.


## Covers
Run
```sh
# SymbiYosys
make reachability FORMAL_TOOL=yosys

# HWC
make reachability
```

## Anvil compiler evidence

Successful Anvil type checks are recorded explicitly rather than represented
by empty log files:

```sh
make anvil_compiler_reports
```

The command writes the correct and accepted-fault compiler logs under
`reports/hwc/`. Compiler-rejected fault targets use the same `ANVIL` executable and
therefore work with either a native installation or the packaged Docker image.
