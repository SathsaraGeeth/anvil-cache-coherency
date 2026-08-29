# Anvil two-client cache-coherency controller

This repository contains a two-client MESI-style coherence controller in
SystemVerilog and Anvil, its SVA/formal/UVM environments, matching simulator
regressions, generated Anvil RTL, and the accompanying reports.

## Download options

| What the recipient wants to do | Download required | Exact commands | What works |
|---|---:|---|---|
| Read RTL, reports, PDFs, and saved logs only | about 5--10 MiB | `GIT_LFS_SKIP_SMUDGE=1 git clone https://github.com/SathsaraGeeth/anvil-cache-coherency.git`<br>`cd anvil-cache-coherency` | Source inspection only; no tools or regressions |
| Run the default regression with an existing OSS CAD Suite | about 9--14 MiB | `GIT_LFS_SKIP_SMUDGE=1 git clone https://github.com/SathsaraGeeth/anvil-cache-coherency.git`<br>`cd anvil-cache-coherency`<br>`git lfs pull --include="tools/docker/vendor/anvil/anvil"`<br>`OSS_CAD_BIN=/path/to/oss-cad-suite/bin ./run_all.sh` | Same open-source regression without downloading another OSS CAD Suite |
| Run the default open-source regression | about 710 MiB | `GIT_LFS_SKIP_SMUDGE=1 git clone https://github.com/SathsaraGeeth/anvil-cache-coherency.git`<br>`cd anvil-cache-coherency`<br>`git lfs pull --include="tools/docker/vendor/anvil/anvil"`<br>`curl -LO https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2026-07-24/oss-cad-suite-linux-x64-20260724.tgz`<br>`tar -xzf oss-cad-suite-linux-x64-20260724.tgz`<br>`OSS_CAD_BIN="$PWD/oss-cad-suite/bin" ./run_all.sh` | `./run_all.sh`: SV and Anvil simulation, SymbiYosys safety checks, and covers |
| Run the optional HWC liveness route in Docker | about 1.1 GiB, plus Docker base/OS packages | `GIT_LFS_SKIP_SMUDGE=1 git clone https://github.com/SathsaraGeeth/anvil-cache-coherency.git`<br>`cd anvil-cache-coherency`<br>`git lfs pull`<br>`tools/docker/build-image.sh` | HWC Properties 8--10, as well as all default checks |

The first option downloads no tool binary. The second downloads only the 4 MiB
Anvil compiler and the 700 MiB OSS CAD Suite. The third additionally downloads
the HWC/Pono/Spot LFS payloads. A prebuilt exported Docker image can also be
shared instead of building the third option locally.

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

The script deliberately excludes UVM because it requires proprietary
simulator (here Altair DSim was used).
It also excludes Properties 8--10 from SymbiYosys: they are unbounded
temporal liveness checks supported by the HWC flow, not by the current
SymbiYosys configuration.

## Tool versions

The checked environment used the following versions:

| Tool | Version / identifier |
|---|---|
| Ubuntu Docker base | 24.04 |
| Bash | 5.2.21 |
| GNU Make | 4.3 |
| C++ compiler | GCC/G++ 11.5.0 |
| OSS CAD Suite archive | `oss-cad-suite-linux-x64-20260724` |
| SymbiYosys | `0.67-4-gfea6e46` |
| Yosys | `0.67+92` (`30fe16c7f-dirty`) |
| Boolector | 3.2.4 |
| Verilator | 5.036 (2025-04-27) |
| Python | 3.13.9 |
| Cocotb host regression | 2.0.1 |
| Cocotb Docker image | 1.9.2 |
| Git LFS | 3.4.1 |
| Anvil binary | SHA-256 `0d59e68d03a05e5edd6f5785c6554ee8c9876f6b634b6b8577d3158c5270aeab` |

## Native prerequisites for the default regression

The one-command run needs the tools listed above. The validated baseline is
Bash 5.2.21, GNU Make 4.3, GCC/G++ 11.5.0, Python 3.13.9, Verilator 5.036,
Cocotb 2.0.1, OSS CAD Suite `20260724` (including `sby`, Yosys,
`read_slang`, and Boolector 3.2.4), and Git LFS 3.4.1. Newer compatible
versions may work, but these are the versions used for the recorded results.

Git LFS is required because the bundled Anvil compiler and the optional
HWC/Pono/Spot tools are LFS objects. The default regression uses Anvil to
regenerate the Anvil RTL; it does not invoke HWC, Pono, or Spot.

For the default regression, fetch only the Anvil compiler. This avoids
downloading the optional HWC/Pono/Spot payloads:

```sh
GIT_LFS_SKIP_SMUDGE=1 git clone git@github.com:SathsaraGeeth/anvil-cache-coherency.git
cd anvil-cache-coherency
git lfs pull --include="tools/docker/vendor/anvil/anvil"
```

### Default-route download and disk budget

Excluding operating-system package installation, a fresh user who does **not**
run HWC needs approximately:

| Item | Network download | Installed / checkout size |
|---|---:|---:|
| Repository source and Git history | about 5--10 MiB | about 11 MiB |
| Required Anvil LFS compiler | 4 MiB | 4 MiB |
| OSS CAD Suite `20260724` | about 700 MiB | about 2.5 GiB extracted |
| **Total** | **about 710 MiB** | **about 2.6 GiB**, plus simulator build products |

The full `git lfs pull` downloads about 377 MiB of LFS objects because it also
fetches HWC, Pono, and Spot. That is unnecessary for the default regression.

### Source-only checkout: no tools

To read the RTL, generated Anvil RTL, reports, formal logs, and PDFs without
downloading any tool binary or OSS CAD Suite, clone with LFS smudging disabled
and do not run `git lfs pull`:

```sh
GIT_LFS_SKIP_SMUDGE=1 git clone git@github.com:SathsaraGeeth/anvil-cache-coherency.git
cd anvil-cache-coherency
```

This source-only checkout is about **5--10 MiB to download** and about
**11 MiB on disk**. It intentionally cannot run `./run_all.sh`, regenerate
Anvil RTL, or execute formal checks, because those actions require the Anvil
compiler and OSS CAD Suite described above.

If `sby` is on `PATH`, `run_all.sh` finds it automatically. Otherwise point it
at an existing OSS CAD Suite installation:

```sh
OSS_CAD_BIN=/path/to/oss-cad-suite/bin ./run_all.sh
```

## Optional HWC liveness route via Docker

The Docker image is the delivery mechanism for the optional, non-open-source
HWC route. It packages HWC together with Pono, Spot, Anvil, and the pinned OSS
CAD Suite. It is not required for `./run_all.sh`, which is the native
open-source regression described above.

Use this image when running the HWC-only unbounded liveness properties:
request-arbitration fairness (Property 8), request-type fairness (Property 9),
and request/response progress (Property 10). The project-specific HWC tools
are obtained by `git lfs pull`; the large OSS CAD Suite is **not** stored in
this repository.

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

For example, run an HWC-only liveness property inside the resulting image:

```sh
docker run --rm -v "$PWD:/work" -w /work \
  memory-subsystem-tools:local formal fairness FORMAL_TOOL=hwc \
  BREAK_FAIRNESS=0
```

The image can also run `shell /work/run_all.sh`, but Docker is not a
requirement for that default open-source suite.

## Layout

- `rtl/`: SystemVerilog controller.
- `rtl_anvil/`: Anvil implementation and generated RTL flow.
- `verification/simulation/`: shared Cocotb/Verilator simulator.
- `verification/formal/cache/`: HWC and SymbiYosys formal properties.
- `verification/formal/channels/`: channel-modeling formal exercises.
- `tools/docker/`: Docker packaging for the optional HWC route.
- `docs/`: assignment, formal rationale, and report.
