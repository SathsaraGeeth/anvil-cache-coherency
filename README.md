# Anvil two-client cache-coherence controller

This repository contains a two-client cache-coherence controller, implemented
in SystemVerilog and Anvil, with simulation, formal, and UVM verification.

## Layout

- `rtl/` — SystemVerilog design.
- `rtl_anvil/` — Anvil implementation.
- `verification/simulation/` — Cocotb/Verilator interactive simulator and regression.
- `verification/formal/cache/` — formal properties and proof runs.
- `verification/uvm/` — UVM verification and saved reports.
- `docs/` — design and property documentation.
- `tools/docker/` — optional reproducible Docker environment.

## Quick start

To inspect the source only:

```sh
GIT_LFS_SKIP_SMUDGE=1 git clone https://github.com/SathsaraGeeth/anvil-cache-coherency.git
cd anvil-cache-coherency
```

To run the default open-source regression, install OSS CAD Suite, then:

```sh
git lfs pull --include="tools/docker/vendor/anvil/anvil"
OSS_CAD_BIN=/path/to/oss-cad-suite/bin ./run_all.sh
```

`./run_all.sh` runs the supported SymbiYosys formal suite and the SystemVerilog
and Anvil simulation regressions. See [the simulation guide](verification/simulation/README.md)
for interactive commands and [the formal guide](verification/formal/cache/README.md)
for individual proof runs. Property descriptions are in `docs/property.pdf`.

If OSS CAD Suite is not already installed, download the validated release:

```sh
curl -LO https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-07-24/oss-cad-suite-linux-x64-20260724.tgz
tar -xzf oss-cad-suite-linux-x64-20260724.tgz
OSS_CAD_BIN="$PWD/oss-cad-suite/bin" ./run_all.sh
```

## Optional Docker environment

Docker is only needed for the unbounded liveness properties. It packages
Pono, Spot, Anvil, and the pinned OSS CAD Suite.

```sh
git lfs pull
tools/docker/build-image.sh
```

## Current limitations

- The SystemVerilog design supports atomics; LR/SC is deferred.
- The Anvil implementation does not support atomics or uncacheable requests.

## Validated tool versions

| Tool | Version |
|---|---|
| Bash | 5.2.21 |
| GNU Make | 4.3 |
| GCC/G++ | 11.5.0 |
| OSS CAD Suite | `20260724` |
| SymbiYosys | `0.67-4-gfea6e46` |
| Yosys | `0.67+92` |
| Boolector | 3.2.4 |
| Verilator | 5.036 |
| Python | 3.13.9 |
| Cocotb | 2.0.1 |
| Git LFS | 3.4.1 |
