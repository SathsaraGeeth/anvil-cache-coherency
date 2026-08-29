Compile filelist.f with a UVM 1.2 simulator and run cache_test

already generated results, VCD may be found in reports
    - uvm/*/reports is intentionally git tracked


How to run:
tool dependent












DONTREADME:

cd /mnt/fileserver/prj/dmctp/EDA/emul/__SCRATCH__/memory_subsytem/verification/uvm/cache_subsytem

export DSIM_HOME=/home/geeth/AltairDSim/2026
export DSIM_LICENSE=/home/geeth/metrics-ca/dsim-license.json
export LD_LIBRARY_PATH="$DSIM_HOME/llvm_small/lib:$DSIM_HOME/lib:$LD_LIBRARY_PATH"

cmake -S . -B build
cmake --build build --target dsim_run --parallel





Run the generated simplified Anvil subsystem with the same UVM environment:

cd ../../../rtl_anvil
make
cd ../verification/uvm/cache_subsytem

cmake -S . -B build_anvil \
  -DDSIM_FILELIST="$PWD/filelist_anvil.f" \
  -DDSIM_TOP=cache_tb_top_anvil \
  -DDSIM_REPORT_DIR="$PWD/reports/anvil"
cmake --build build_anvil --target dsim_run --parallel

The Anvil implementation intentionally supports only cacheable loads/stores.
See reports/anvil/summary.txt for the categorized full-regression result.

