# Anvil two-client cache-coherency controller

This repository contains a two-client MESI-style coherence controller in
SystemVerilog and Anvil, its SVA/formal environments, matching simulator
regressions, generated Anvil RTL, and the accompanying report.

The protocol has explicit request, grant, invalidation, and acknowledgement
messages. The Anvil cache also exposes `IS` and `IM` transient states while a
GETS or GETM operation waits for its grant.

## One-command open-source regression

From the repository root, run:

```sh
./run_all.sh
```

It runs, in order:

1. the SystemVerilog simulator regression;
2. the Anvil-generated-RTL simulator regression, limited to the Anvil port's
   supported load/store operations;
3. each SymbiYosys-supported safety property on the correct RTL and its
   deliberately broken variant, checking that the latter produces a
   counterexample; and
4. the SymbiYosys reachability covers.

The script deliberately excludes UVM because it requires proprietary Altair
DSim. It also excludes Properties 8--10 from SymbiYosys: they are unbounded
temporal liveness checks supported by the HWC flow, not by the current
SymbiYosys configuration.

## Native prerequisites

The one-command run needs:

- Bash, GNU Make, a C++ compiler, and Python 3;
- Verilator and Cocotb;
- OSS CAD Suite, including `sby`, Yosys, `read_slang`, and a supported SMT
  solver; and
- Git LFS, because the bundled Anvil/HWC/Pono/Spot binaries are stored as LFS
  objects.

After cloning, fetch those binaries:

```sh
git lfs pull
```

If `sby` is on `PATH`, `run_all.sh` finds it automatically. Otherwise point it
at an existing OSS CAD Suite installation:

```sh
OSS_CAD_BIN=/path/to/oss-cad-suite/bin ./run_all.sh
```

## Optional Docker flow

Docker is optional. Use it when you do not want to install the native tools or
need a reproducible Linux environment. The project-specific tools are obtained
by `git lfs pull`; the large OSS CAD Suite is **not** stored in this repository.

The Docker build uses an existing suite or archive when supplied. If neither is
supplied, it downloads the pinned official OSS CAD Suite archive during the
build:

```sh
tools/docker/build-image.sh
```

Avoid the download by reusing a local installation or archive:

```sh
OSS_CAD_SUITE_DIR=/path/to/oss-cad-suite tools/docker/build-image.sh
OSS_CAD_SUITE_ARCHIVE=/path/to/oss-cad-suite-linux-x64.tgz \
  tools/docker/build-image.sh
```

Run the same complete open-source suite inside the resulting image:

```sh
docker run --rm -v "$PWD:/work" -w /work \
  memory-subsystem-tools:local shell /work/run_all.sh
```

## Tool versions

The checked environment used the following versions:

| Tool | Version / identifier |
|---|---|
| Ubuntu Docker base | 24.04 |
| OSS CAD Suite archive | `oss-cad-suite-linux-x64-20260724` |
| SymbiYosys | `0.67-4-gfea6e46` |
| Yosys | `0.67+92` (`30fe16c7f-dirty`) |
| Boolector | 3.2.4 |
| Verilator | 5.036 (2025-04-27) |
| Python | 3.13.9 |
| Cocotb host regression | 2.0.1 |
| Cocotb Docker image | 1.9.2 |
| Anvil binary | SHA-256 `0d59e68d03a05e5edd6f5785c6554ee8c9876f6b634b6b8577d3158c5270aeab` |
| HWC binary | SHA-256 `8878109408ee85919cfd5fb44e18bf875f7a693bd91f64354f3f3099f4d6ac7f` |

Anvil and HWC do not provide a stable command-line version option in the
bundled binaries, so their SHA-256 values are recorded instead.

## Layout

- `rtl/`: SystemVerilog controller.
- `rtl_anvil/`: Anvil implementation and generated RTL flow.
- `verification/simulation/`: shared Cocotb/Verilator simulator.
- `verification/formal/cache/`: HWC and SymbiYosys formal properties.
- `verification/formal/channels/`: channel-modeling formal exercises.
- `tools/docker/`: optional reproducible tool environment.
- `docs/`: assignment, formal rationale, and report.
