SIM ?= verilator
.DEFAULT_GOAL := sim
TOPLEVEL_LANG := verilog
TOPLEVEL := simulation_top
COCOTB_TEST_MODULES := simulation
BREAK_MUEXC_CACHE_REQ ?= 0
BREAK_SCOREBOARD_SAME_LINE ?= 0
BREAK_EXCLUSIVE_OWNER ?= 0
BREAK_SNOOP_ACK_MATCH ?= 0
BREAK_STALLED_OUTPUT_STABILITY ?= 0
BREAK_WRITABLE_STATE_CHECK ?= 0
BREAK_TRANSIENT_STATE_STABILITY ?= 0
BREAK_LATEST_COHERENT_WRITE ?= 0
BREAK_FAIRNESS ?= 0
BREAK_REQUEST_RESPONSE_PROGRESS ?= 0

RTL_IMPL ?= rtl
export RTL_IMPL
RTL := ../../rtl
ANVIL_RTL := ../../rtl_anvil
ANVIL_SOURCES := $(wildcard $(ANVIL_RTL)/common/*.anvil \
                            $(ANVIL_RTL)/cache/*.anvil \
                            $(ANVIL_RTL)/coherency/*.anvil \
                            $(ANVIL_RTL)/main_memory/*.anvil \
                            $(ANVIL_RTL)/top/*.anvil)

ifeq ($(RTL_IMPL),anvil)
ANVIL_GENERATED := $(abspath $(ANVIL_RTL)/build/cache_system.sv.anvil.sv)
VERILOG_SOURCES := \
    $(ANVIL_GENERATED) \
    $(abspath simulation_top_anvil.sv)

$(ANVIL_GENERATED): $(ANVIL_SOURCES)
	$(MAKE) -C $(ANVIL_RTL)

results.xml: $(ANVIL_GENERATED)
else
VERILOG_SOURCES := \
    $(abspath $(RTL)/common/core_pkg.sv) \
    $(abspath $(RTL)/coherency/coherency_pkg.sv) \
    $(abspath $(RTL)/cache/cache_pkg.sv) \
    $(abspath $(RTL)/common/interface_pkg.sv) \
    $(abspath $(RTL)/coherency/directory_pkg.sv) \
    $(abspath $(RTL)/common/sram_1rw.sv) \
    $(abspath $(RTL)/common/sram_1r1w.sv) \
    $(abspath $(RTL)/common/random_pulse.sv) \
    $(abspath $(RTL)/cache/cache.sv) \
    $(abspath $(RTL)/coherency/directory.sv) \
    $(abspath $(RTL)/main_memory/arbiter.sv) \
    $(abspath $(RTL)/main_memory/main_memory.sv) \
    $(abspath $(RTL)/top/top.sv) \
    $(abspath simulation_top.sv)
endif

COMPILE_ARGS += --timing -Wno-fatal

ifeq ($(BREAK_MUEXC_CACHE_REQ),1)
COMPILE_ARGS += -DKILL_MUEXC_CACHE_REQ_ACCEPT
endif

ifeq ($(BREAK_SCOREBOARD_SAME_LINE),1)
COMPILE_ARGS += -DKILL_SCOREBOARD_SAME_LINE
endif

ifeq ($(BREAK_EXCLUSIVE_OWNER),1)
COMPILE_ARGS += -DKILL_EXCLUSIVE_OWNER
endif

ifeq ($(BREAK_SNOOP_ACK_MATCH),1)
COMPILE_ARGS += -DKILL_SNOOP_ACK_MATCH -DINJECT_BAD_SNOOP_ACK
endif

ifeq ($(BREAK_STALLED_OUTPUT_STABILITY),1)
COMPILE_ARGS += -DKILL_STALLED_OUTPUT_STABILITY
endif

ifeq ($(BREAK_WRITABLE_STATE_CHECK),1)
COMPILE_ARGS += -DKILL_WRITABLE_STATE_CHECK
endif

ifeq ($(BREAK_TRANSIENT_STATE_STABILITY),1)
COMPILE_ARGS += -DKILL_TRANSIENT_STATE_STABILITY
endif

ifeq ($(BREAK_LATEST_COHERENT_WRITE),1)
COMPILE_ARGS += -DKILL_LATEST_COHERENT_WRITE
endif

ifeq ($(BREAK_FAIRNESS),1)
COMPILE_ARGS += -DKILL_FAIRNESS
endif

ifeq ($(BREAK_REQUEST_RESPONSE_PROGRESS),1)
COMPILE_ARGS += -DKILL_REQUEST_RESPONSE_PROGRESS
endif


include $(shell cocotb-config --makefiles)/Makefile.sim
