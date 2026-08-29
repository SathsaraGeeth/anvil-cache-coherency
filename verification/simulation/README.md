## Simulation

TLM based interactive simulator.

How to start:
```sh
make
```

Transactions:
```text
load CLIENT HEX_ADDRESS
store CLIENT HEX_ADDRESS HEX_DATA
amo_add CLIENT HEX_ADDRESS HEX_DATA
amo_add_uc CLIENT HEX_ADDRESS HEX_DATA
quit
```

`;` separates sequential command groups.
`&` submits transactions in the same cycle.

run automated: 

```sh
make clean
SIM_REGRESSION=1 make -j64
```

Run the Anvil version:

```sh
make clean
RTL_IMPL=anvil make -j4
```

It supports cacheable loads and stores. The atomic examples below are for the
SystemVerilog RTL implementation only.
Atomic and uncacheable commands are accepted by the 
simulator adapter and returned with `atomic_success=False`.



#### Interesting sequences of transactions to try out:

1. a cold miss followed by cache hits
```text
load 0 0x100
store 0 0x100 0x10
load 0 0x100
```
2. false sharing: the clients repeatedly write different words in the same
64B cache line. Ownership still moves between them because coherence is
tracked at line granularity (A focus in HPC - think about what happen to the performance)

```text
mem> store 0 0x900 0x11; store 1 0x908 0x22; store 0 0x900 0x33; store 1 0x908 0x44; load 0 0x900; load 0 0x908;
```

How to avoid this in C
```c
#include <stdint.h>

/* independently written values on separate 64B lines */
typedef struct {
    _Alignas(64) uint64_t value;
    uint8_t padding[64 - sizeof(uint64_t)];
} counter_t;

counter_t counters[2];

void thread_0(void) {
    counters[0].value++;
}

void thread_1(void) {
    counters[1].value++;
}
```

3. same cycle requests: `&`
```text
store 0 0x900 0x11 & store 1 0x908 0x22
```

4. read sharing: client 1 requests a line modified by client 0, causing a snoop,
data forwarding, and an M->S transition
```text
store 0 0x200 0x22
load 1 0x200
load 0 0x200
```

5. write ownership transfer: client 1 takes exclusive(E) ownership from client 0
```text
store 0 0x300 0x33
store 1 0x300 0x44
load 0 0x300
load 1 0x300
```

6. atomic hit: the atomic executes locally while the line is in M state
```text
store 0 0x400 0x10
amo_add 0 0x400 0x5
load 0 0x400
```

7. atomic permission upgrade: the line first becomes shared, then client 1
upgrades S->M before performing the atomic operation.
```text
store 0 0x500 0x10
load 1 0x500
amo_add 1 0x500 0x5
load 0 0x500
load 1 0x500
```

8. atomic ownership transfer: the atomic requester obtains data and ownership
from the other cache
```text
store 0 0x600 0x20
amo_add 1 0x600 0x3
load 0 0x600
load 1 0x600
```

9. set pressure and dirty eviction: these five addresses map to the same set in
the N-way(N=4) cache. The final load revisits the first line after replacement
```text
store 0 0x0000 0x10
store 0 0x1000 0x11
store 0 0x2000 0x12
store 0 0x3000 0x13
store 0 0x4000 0x14
load 0 0x0000
```

10. misaligned cacheable atomic: the 8B operation at `0x73c` cannot use the
ordinary cache pipeline and is handled by the bus-lock path
```text
store 0 0x700 0x10
amo_add 1 0x73c 0x2
load 0 0x700
```
The RTL routes this request through the bus-lock path by excluding bus-lock
operations from the ordinary cacheable pipeline. The regression checks that
the modified data in the first line is preserved and that the atomic response
reports success correctly.

11. aligned uncacheable atomic: uncacheable atomics always use the bus-lock path
```text
amo_add_uc 0 0x800 0x5
amo_add_uc 1 0x800 0x3
```
