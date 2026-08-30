# Simulation

Interactive transaction-level simulation for the two-client cache-coherence
controller.

## Run

From this directory:

```sh
make clean
make -j"$(nproc)"
```

Run the automated SystemVerilog regression:

```sh
make clean
SIM_REGRESSION=1 make -j"$(nproc)"
```

Run the Anvil implementation:

```sh
make clean
RTL_IMPL=anvil ANVIL=../../tools/docker/vendor/anvil/anvil make -j"$(nproc)"
```

`ANVIL` may instead name a locally installed compiler.

## Interactive commands

```text
load CLIENT HEX_ADDRESS
store CLIENT HEX_ADDRESS HEX_DATA
amo_add CLIENT HEX_ADDRESS HEX_DATA
amo_add_uc CLIENT HEX_ADDRESS HEX_DATA
quit
```

Use `;` for sequential commands and `&` to submit commands in the same cycle.
The SystemVerilog model prints cache-line states for both clients at each trace
event; the Anvil model exposes bus activity only. `atomic_success` is meaningful
for LR/SC operations; ordinary loads, stores, and AMOs report `True`.

The Anvil implementation supports cacheable loads and stores. Atomic and
uncacheable examples apply to the SystemVerilog implementation only; the Anvil
adapter returns `atomic_success=False` for those commands.

## Example transactions

1. Cold miss followed by cache hits:

   ```text
   load 0 0x100
   store 0 0x100 0x10
   load 0 0x100
   ```

2. False sharing: different words in one 64-byte line still transfer ownership.

   ```text
   store 0 0x900 0x11; store 1 0x908 0x22; store 0 0x900 0x33; store 1 0x908 0x44; load 0 0x900; load 0 0x908
   ```

3. Same-cycle requests:

   ```text
   store 0 0x900 0x11 & store 1 0x908 0x22
   ```

4. Read sharing: client 1 reads a line modified by client 0, forwarding data
   and making the line shared.

   ```text
   store 0 0x200 0x22
   load 1 0x200
   load 0 0x200
   ```

5. Write ownership transfer: client 1 takes M ownership and invalidates client 0.

   ```text
   store 0 0x300 0x33
   store 1 0x300 0x44
   load 0 0x300
   load 1 0x300
   ```

6. Atomic hit in M state:

   ```text
   store 0 0x400 0x10
   amo_add 0 0x400 0x5
   load 0 0x400
   ```

7. Atomic permission upgrade from S to M:

   ```text
   store 0 0x500 0x10
   load 1 0x500
   amo_add 1 0x500 0x5
   load 0 0x500
   load 1 0x500
   ```

8. Atomic ownership transfer:

   ```text
   store 0 0x600 0x20
   amo_add 1 0x600 0x3
   load 0 0x600
   load 1 0x600
   ```

9. Set pressure and dirty eviction: these five addresses map to one set of the
   four-way cache; the final load revisits the evicted line.

   ```text
   store 0 0x0000 0x10
   store 0 0x1000 0x11
   store 0 0x2000 0x12
   store 0 0x3000 0x13
   store 0 0x4000 0x14
   load 0 0x0000
   ```

10. Misaligned cacheable atomic using the bus-lock path:

    ```text
    store 0 0x700 0x10
    amo_add 1 0x73c 0x2
    load 0 0x700
    ```

11. Aligned uncacheable atomics using the bus-lock path:

    ```text
    amo_add_uc 0 0x800 0x5
    amo_add_uc 1 0x800 0x3
    ```
