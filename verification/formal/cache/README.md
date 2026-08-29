# Directory formal verification

Run these commands from this directory. 
Each property includes its formal run and simulator run; 
`0` is correct and `1` is injected fault.

### FORMAL_TOOL=yosys to choose SymbiYosys

And for each there is a suggested sequence for the
interactive simulator. Read more `/verification/simulation/README.md`

Formal logs are written to `reports/`.

SymbiYosys reports are written to `report_sby/`

Latest run is already saved into `simulation/reports` and `formal/reports`.

## Property 1 — request mutual exclusion
Formal:
```sh
make muexc FORMAL_TOOL=hwc BREAK_MUEXC_CACHE_REQ=0
make muexc FORMAL_TOOL=hwc BREAK_MUEXC_CACHE_REQ=1
make muexc FORMAL_TOOL=yosys BREAK_MUEXC_CACHE_REQ=0
make muexc FORMAL_TOOL=yosys BREAK_MUEXC_CACHE_REQ=1
make muexc_anvil
make muexc_anvil_compiler_fault
```
The first Anvil command formally checks the generated RTL from the accepted
source. The second command checks the faulty source and is expected to stop at
Anvil compilation. There is no fabricated generated-RTL formal run for a source
that the compiler rejected.

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_MUEXC_CACHE_REQ=0
cd ../../simulation; make clean; make BREAK_MUEXC_CACHE_REQ=1
```
At `mem>`: `store 0 0x100 0x11 & store 1 0x200 0x22`

## Property 2 — unique outstanding line reservation
Formal:
```sh
make scoreboard FORMAL_TOOL=hwc BREAK_SCOREBOARD_SAME_LINE=0
make scoreboard FORMAL_TOOL=hwc BREAK_SCOREBOARD_SAME_LINE=1
make scoreboard FORMAL_TOOL=yosys BREAK_SCOREBOARD_SAME_LINE=0
make scoreboard FORMAL_TOOL=yosys BREAK_SCOREBOARD_SAME_LINE=1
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
Formal:
```sh
make exclusive_owner FORMAL_TOOL=hwc BREAK_EXCLUSIVE_OWNER=0
make exclusive_owner FORMAL_TOOL=hwc BREAK_EXCLUSIVE_OWNER=1
make exclusive_owner FORMAL_TOOL=yosys BREAK_EXCLUSIVE_OWNER=0
make exclusive_owner FORMAL_TOOL=yosys BREAK_EXCLUSIVE_OWNER=1
make exclusive_owner_alt BREAK_EXCLUSIVE_OWNER_ALT=0
make exclusive_owner_alt BREAK_EXCLUSIVE_OWNER_ALT=1
make exclusive_owner_anvil BREAK_EXCLUSIVE_OWNER_ANVIL=0
make exclusive_owner_anvil BREAK_EXCLUSIVE_OWNER_ANVIL=1
make exclusive_owner_anvil_compiler_fault
```
The Anvil correct/broken formal logs are
`reports/property3_anvil_formal_{correct,broken}.log` (depth 8). The final
command is expected to reject the alternative double-writer source and records
the diagnostic in `reports/property3_anvil_compiler_rejected.log`.
The alternative SV fault clears and then restores a sharer during GETM. Its
reports are `reports/property3_formal_alt_{correct,broken}.log`; correct passes
and broken fails at depth 16.
Simulator:
```sh
cd ../../simulation; make clean; make BREAK_EXCLUSIVE_OWNER=0
cd ../../simulation; make clean; make BREAK_EXCLUSIVE_OWNER=1
```
At `mem>`: `store 0 0x0 0x11; load 1 0x0; store 0 0x0 0x22; load 1 0x0`

## Property 4 — matching snoop acknowledgement/order
Formal:
```sh
make ack_match FORMAL_TOOL=hwc BREAK_SNOOP_ACK_MATCH=0
make ack_match FORMAL_TOOL=hwc BREAK_SNOOP_ACK_MATCH=1
make ack_match FORMAL_TOOL=yosys BREAK_SNOOP_ACK_MATCH=0
make ack_match FORMAL_TOOL=yosys BREAK_SNOOP_ACK_MATCH=1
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
Formal:
```sh
make stability FORMAL_TOOL=hwc BREAK_STALLED_OUTPUT_STABILITY=0
make stability FORMAL_TOOL=hwc BREAK_STALLED_OUTPUT_STABILITY=1
make stability FORMAL_TOOL=yosys BREAK_STALLED_OUTPUT_STABILITY=0
make stability FORMAL_TOOL=yosys BREAK_STALLED_OUTPUT_STABILITY=1
make stability_alt BREAK_STALLED_OUTPUT_STABILITY_ALT=0
make stability_alt BREAK_STALLED_OUTPUT_STABILITY_ALT=1
make stability_anvil BREAK_STALLED_OUTPUT_STABILITY_ANVIL=0
make stability_anvil BREAK_STALLED_OUTPUT_STABILITY_ANVIL=1
make stability_anvil_compiler_fault
```
The Anvil generated-RTL logs are
`reports/property5_anvil_formal_{correct,broken}.log` (depth 12). The compiler
fault attempts to mutate a register borrowed by a stalled send; its expected
rejection is in `reports/property5_anvil_compiler_rejected.log`.
The alternative SV fault drops `VALID` during a stall. Its reports are
`reports/property5_formal_alt_{correct,broken}.log`; correct passes and broken
fails at depth 8.

Simulator: no interactive reproduction is currently claimed. The simulator
keeps the response consumer ready and does not expose a command for driving
downstream `READY`. This property is therefore checked in the formal
environment, where backpressure is an environment-controlled input.

## Property 5b — writable coherence state
Formal:
```sh
make writable_state FORMAL_TOOL=hwc BREAK_WRITABLE_STATE_CHECK=0
make writable_state FORMAL_TOOL=hwc BREAK_WRITABLE_STATE_CHECK=1
make writable_state FORMAL_TOOL=yosys BREAK_WRITABLE_STATE_CHECK=0
make writable_state FORMAL_TOOL=yosys BREAK_WRITABLE_STATE_CHECK=1
make writable_state_alt BREAK_WRITABLE_STATE_ALT=0
make writable_state_alt BREAK_WRITABLE_STATE_ALT=1
make writable_state_anvil BREAK_WRITABLE_STATE_ANVIL=0
make writable_state_anvil BREAK_WRITABLE_STATE_ANVIL=1
make writable_state_anvil_compiler_fault
```
The Anvil formal logs are
`reports/property5_write_anvil_formal_{correct,broken}.log` (depth 12). The
zero-cycle permission-bypass rejection is collected in
`reports/property5_write_anvil_compiler_rejected.log`.
The alternative SV fault permits a Shared-state write commit. Its reports are
`reports/property5_write_state_formal_alt_{correct,broken}.log`; correct passes
and broken fails at depth 24.
Simulator:
```sh
cd ../../simulation; make clean; make BREAK_WRITABLE_STATE_CHECK=0
cd ../../simulation; make clean; make BREAK_WRITABLE_STATE_CHECK=1
```
At `mem>`: `store 0 0x500 0x10; load 1 0x500; store 1 0x500 0x20; load 0 0x500; load 1 0x500`

## Property 6 — transient-state stability
Formal:
```sh
make transient_state FORMAL_TOOL=hwc BREAK_TRANSIENT_STATE_STABILITY=0
make transient_state FORMAL_TOOL=hwc BREAK_TRANSIENT_STATE_STABILITY=1
make transient_state FORMAL_TOOL=yosys BREAK_TRANSIENT_STATE_STABILITY=0
make transient_state FORMAL_TOOL=yosys BREAK_TRANSIENT_STATE_STABILITY=1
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
Formal:
```sh
make latest_write FORMAL_TOOL=hwc BREAK_LATEST_COHERENT_WRITE=0
make latest_write FORMAL_TOOL=hwc BREAK_LATEST_COHERENT_WRITE=1
make latest_write FORMAL_TOOL=yosys BREAK_LATEST_COHERENT_WRITE=0
make latest_write FORMAL_TOOL=yosys BREAK_LATEST_COHERENT_WRITE=1
make latest_write_alt BREAK_LATEST_COHERENT_WRITE_ALT=0
make latest_write_alt BREAK_LATEST_COHERENT_WRITE_ALT=1
make latest_write_anvil BREAK_LATEST_WRITE_ANVIL=0
make latest_write_anvil BREAK_LATEST_WRITE_ANVIL=1
make latest_write_anvil_compiler_fault
```

The correct generated RTL passes BMC through depth 16. The injected source also
compiles, but its generated RTL fails at step 6 when client 1 reads the stored
value with bit zero inverted. SymbiYosys is used for this generated-RTL check;
artifacts are kept under `report_sby/property7_anvil_{correct,broken}` and the
summary logs under `reports/property7_anvil_formal_{correct,broken}.log`.
The independent-branch ordering fault is expected to be compiler rejected; its
diagnostic is in `reports/property7_anvil_compiler_rejected.log`.
The alternative SV fault returns the value preceding the latest write. Its
reports are `reports/property7_formal_alt_{correct,broken}.log`; correct passes
and broken fails at depth 8.

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_LATEST_COHERENT_WRITE=0
cd ../../simulation; make clean; make BREAK_LATEST_COHERENT_WRITE=1
```
At `mem>`: `store 0 0x700 0x44; load 1 0x700; load 0 0x700`

## Property 8 — request-arbitration fairness
Formal:
```sh
make fairness FORMAL_TOOL=hwc BREAK_FAIRNESS=0
make fairness FORMAL_TOOL=hwc BREAK_FAIRNESS=1
make fairness_anvil BREAK_FAIRNESS_ANVIL=0
make fairness_anvil BREAK_FAIRNESS_ANVIL=1
```
The RTL run uses the request-arbiter cone in `env/directory_fair_coi.sv`.
The correct report proves justice and strong fairness for both clients;
the injected RTL fault fails client 0 justice. This SVA liveness flow is
HWC-only.

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_FAIRNESS=0
cd ../../simulation; make clean; make BREAK_FAIRNESS=1
```
At `mem>`: alternate `load 0 0x100 & load 1 0x200` requests under contention

## Property 9 — cacheable/uncacheable weak fairness
Formal:
```sh
make type_fair FORMAL_TOOL=hwc BREAK_REQUEST_TYPE_FAIRNESS=0
make type_fair FORMAL_TOOL=hwc BREAK_REQUEST_TYPE_FAIRNESS=1
```
Note: FORMAL_TOOL=yosys, won't work.

Simulator:
```sh
cd ../../simulation; make clean; make BREAK_REQUEST_TYPE_FAIRNESS=0
cd ../../simulation; make clean; make BREAK_REQUEST_TYPE_FAIRNESS=1
```
RTL only. The current Anvil request type has no uncacheable or bus-lock
operation. The simulation adapter completes unsupported requests with
`atomic_success=False` without sending them into the generated Anvil system.
At `mem>`: mix cacheable loads/stores with the uncacheable bus-lock command.

## Property 10 — GETS/GETM response progress
Formal:
```sh
make request_progress FORMAL_TOOL=hwc BREAK_REQUEST_RESPONSE_PROGRESS=0
make request_progress FORMAL_TOOL=hwc BREAK_REQUEST_RESPONSE_PROGRESS=1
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
make reachability
make reachability FORMAL_TOOL=yosys
```

## Anvil compiler evidence

Successful Anvil type checks are recorded explicitly rather than represented
by empty log files:

```sh
make anvil_compiler_reports
```

The command writes the correct and accepted-fault compiler logs under
`reports/`. Compiler-rejected fault targets use the same `ANVIL` executable and
therefore work with either a native installation or the packaged Docker image.
