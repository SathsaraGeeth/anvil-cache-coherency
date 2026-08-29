# Channel-model formal verification

Formally checks the four generated Anvil channel examples in

`docs/examples/channel_modeling`.

The safety run proves all of the following at BMC depth 24:

1. No loss/no duplication: an output transfer has one retained accepted input.
2. FIFO ordering: the response payload matches the oldest unmatched input.
3. Backpressure stability: a stalled output retains valid and payload.
4. Boundary occupancy: at most one request is unmatched at this serialized


Run all proof:

```sh
cd verification/formal/channels
make all
```

Run one model:

```sh
make case_i
make case_i_progress
```
