# Optional HWC Docker environment

This packages HWC, Pono/Spot, OSS CAD Suite (SymbiYosys, Yosys with
`read_slang`, Boolector, and `yosys-smtbmc`), Verilator, Icarus, Python/Cocotb,
compilers, and LaTeX. Project-specific tools are vendored in
`tools/docker/vendor/`.
This includes the Z3 runtime library required by the vendored HWC executable.

It is not required for the default native `./run_all.sh` regression. Use it for
the HWC-only unbounded liveness properties: Properties 8, 9, and 10.

The large OSS CAD Suite is deliberately not vendored: the build accepts an existing installation or archive, and otherwise downloads the official Linux x64 archive.

The UVM uses proprietary Altair DSim, so it cannot be bundled in
this image. The image targets Linux x86-64; Docker Desktop provides Linux on Windows and macOS.

The build script defaults to ‘linux/amd64’ because the vendored Anvil binary and
OSS CAD Suite archive are x86-64. Override this only when replacing those tools
with compatible binaries for another architecture.


```sh
cd /mnt/fileserver/prj/memory_system
tools/docker/build-image.sh
```


Use an existing extracted suite instead of downloading it:

```sh
OSS_CAD_SUITE_DIR=/path/to/oss-cad-suite tools/docker/build-image.sh
```

Or use a previously downloaded official archive:

```sh
OSS_CAD_SUITE_ARCHIVE=/path/to/oss-cad-suite-linux-x64.tgz \
    tools/docker/build-image.sh
```

The default is the pinned official YosysHQ Linux x64 archive `20260724`, verified
with SHA-256 `ed363f93d6f5303c5cb8ecfb79b3f4fee7b40b958ad5f293c8c66906d5ffc14a`.
Override both `OSS_CAD_SUITE_URL` and `OSS_CAD_SUITE_SHA256` for an institutional
mirror or another version; set `OSS_CAD_SUITE_SHA256=skip` only when a checksum
cannot be supplied.

Export/import the completed image for another machine:

```sh
tools/docker/export-image.sh
# On the recipient machine:
gunzip -c tools/docker/memory-subsystem-tools-linux-amd64.tar.gz | docker load
```

Run a mounted checkout:

```sh
export MEMORY_SUBSYSTEM=$PWD
docker run --rm -it -v "$MEMORY_SUBSYSTEM:/work" \
    memory-subsystem-tools:local formal muexc FORMAL_TOOL=hwc BREAK_MUEXC_CACHE_REQ=0
docker run --rm -it -v "$MEMORY_SUBSYSTEM:/work" \
    memory-subsystem-tools:local formal fairness FORMAL_TOOL=hwc \
    PROOF_BACKEND=liveness BREAK_FAIRNESS=0
docker run --rm -it -v "$MEMORY_SUBSYSTEM:/work" \
    memory-subsystem-tools:local formal muexc FORMAL_TOOL=yosys BREAK_MUEXC_CACHE_REQ=0
docker run --rm -it -v "$MEMORY_SUBSYSTEM:/work" \
    memory-subsystem-tools:local simulation
docker run --rm -it -v "$MEMORY_SUBSYSTEM:/work" \
    memory-subsystem-tools:local shell
docker run --rm -it -v "$MEMORY_SUBSYSTEM:/work" \
    memory-subsystem-tools:local anvil check
```

After building or loading the image, validate all bundled command-line tools:

```sh
tools/docker/verify-image.sh
```

`formal` runs the formal Makefile, `simulation` runs the Verilator/Python
simulation Makefile, `anvil` runs the Anvil Makefile, and `shell` opens Bash in
the mounted checkout. The project is mounted read/write because simulations and
formal runs produce reports and build products under `/work`.

Mount the repository root at `/work`. If a container shell shows the formal
property directories directly under `/work`, the formal-cache subdirectory was
mounted instead; run `make` there directly, or recreate the container with the
repository root mounted.

The formal Makefile uses the packaged `anvil` executable directly for both
successful type checks and expected compiler-rejection experiments. No external
Anvil source checkout, OPAM switch, or Dune build is required inside the image.
