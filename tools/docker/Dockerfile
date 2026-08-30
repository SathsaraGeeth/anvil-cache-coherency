FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash ca-certificates cmake curl g++ gcc git make ninja-build pkg-config \
    python3 python3-dev python3-pip python3-venv tcl iverilog verilator z3 \
    libgmp10 libjson-c5 libmpfr6 \
    latexmk texlive-latex-base texlive-latex-recommended texlive-publishers \
    && rm -rf /var/lib/apt/lists/*
RUN python3 -m pip install --break-system-packages cocotb==1.9.2
COPY oss-cad-suite-linux-x64.tgz /tmp/oss-cad-suite.tgz
RUN mkdir -p /opt \
 && tar -xzf /tmp/oss-cad-suite.tgz -C /opt \
 && rm /tmp/oss-cad-suite.tgz

COPY vendor/hwc/hwc /opt/memory-tools/bin/hwc
COPY vendor/hwc/libvir_runtime.so /opt/memory-tools/lib/
COPY vendor/z3/libz3.so.4 /opt/memory-tools/lib/
COPY vendor/spot/libspot.so.0.0.0 /opt/memory-tools/lib/
COPY vendor/spot/libbddx.so.0.0.0 /opt/memory-tools/lib/
COPY vendor/pono/pono /opt/memory-tools/bin/pono
COPY vendor/pono/libpono.so /usr/local/lib/
COPY vendor/pono/pono /mnt/fileserver/prj/dmctp/EDA/external/pono/build/pono
COPY vendor/anvil/anvil /opt/memory-tools/bin/anvil
COPY entrypoint.sh /opt/memory-tools/entrypoint.sh

RUN ln -sf libspot.so.0.0.0 /opt/memory-tools/lib/libspot.so.0 \
 && ln -sf libbddx.so.0.0.0 /opt/memory-tools/lib/libbddx.so.0 \
 && ldconfig \
 && mkdir -p /mnt/fileserver/prj/dmctp/EDA/emul/compiler/vir/runtime/include \
 && chmod +x /opt/memory-tools/bin/hwc /opt/memory-tools/bin/pono /opt/memory-tools/bin/anvil /opt/memory-tools/entrypoint.sh \
 && /opt/oss-cad-suite/bin/yosys -Q -p 'help read_slang' >/dev/null \
 && /opt/oss-cad-suite/bin/sby --version >/dev/null \
 && verilator --version >/dev/null \
 && python3 -c 'import cocotb'

ENV PATH=/opt/memory-tools/bin:/opt/oss-cad-suite/bin:${PATH}
ENV LD_LIBRARY_PATH=/opt/memory-tools/lib
ENV HWC=/opt/memory-tools/bin/hwc
ENV OSS_CAD_BIN=/opt/oss-cad-suite/bin
ENV SBY=/opt/oss-cad-suite/bin/sby
ENV ANVIL=/opt/memory-tools/bin/anvil
WORKDIR /work
ENTRYPOINT ["/opt/memory-tools/entrypoint.sh"]
