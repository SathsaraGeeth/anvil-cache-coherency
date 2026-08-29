# Simplified coherent cache subsystem in Anvil

This is a compact functional reference for `../rtl`, not a 1-1
translation. It contains two private MESI caches, a shared directory, and a
backing memory.

The model uses 256 directly indexed 64-byte lines, matching the number of line
storage entries in the 64-set, four-way RTL cache while retaining simpler direct
indexing. It implements CPU 64-bit loads/stores, I/S/E/M stable states, the
transient I-to-Shared (`IS`) and I-to-Modified (`IM`) acquisition states,
upgrades, downgrades, invalidations, dirty cache-to-cache forwarding,
writeback, and directory arbitration.

The coherence protocol is explicit in `coherency/protocol.anvil`:

- requests: `coh_get_s`, `coh_get_m`, and `coh_writeback`;
- grants: `grant_s`, `grant_e`, `grant_m`, and `grant_writeback_done`;
- invalidations/downgrades: `snoop_invalidate` and `snoop_downgrade`;
- acknowledgements: `ack_invalidate`, `ack_downgrade`, and `ack_not_present`.

On a cache miss or upgrade, the cache stores the active CPU request and enters
`IS` or `IM` before sending the request. It remains in that transient state
while the directory transaction spans one or more cycles, then installs the
line and state carried by the matching grant.

The top accepts one CPU transaction at a time using round-robin selection. This
keeps snoops deadlock-free without adding the independent pipelines and MSHRs of
the full RTL.

It omits MSHRs, replacement policy, atomics, bus locks, random latency, and the
deep pipelines in `../rtl`.

```text
make check
make
```

The generated file is `build/cache_system.sv.anvil.sv`.
