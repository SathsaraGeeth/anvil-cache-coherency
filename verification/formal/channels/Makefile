HWC ?= ../../../../../compiler/build/hwc
ANVIL_ROOT ?= ../../../../anvil/complier/anvil

CASES := i ii iii iv
.PHONY: all safety progress compiler_faults case_i case_ii case_iii case_iv clean

all: safety progress

compiler_faults:
	@mkdir -p reports
	@for src in anvil_faults/*.anvil; do \
		name=$$(basename $$src .anvil); \
		set +e; cd $(ANVIL_ROOT) && eval "$$(opam env)" && \
			dune exec anvil -- -just-check $(abspath $$src) \
			> $(abspath reports)/$${name}_compiler.log 2>&1; \
		status=$$?; cd - >/dev/null; \
		cat reports/$${name}_compiler.log; \
		if [ $$status -eq 0 ]; then echo "$$name: compiler accepted"; \
		else echo "$$name: compiler rejected"; fi; \
	done

safety: $(addprefix case_,$(CASES))

progress: $(addsuffix _progress,$(addprefix case_,$(CASES)))

define run_case_safety
	@mkdir -p reports build
	@{ \
		echo "+incdir+$(abspath env)"; \
		echo "$(abspath ../../../docs/examples/channel_modeling/generated/case_$(1).sv.anvil.sv)"; \
		echo "$(abspath env/channel_case_$(1)_formal.sv)"; \
	} > build/case_$(1).f
	@sed -e 's|CHANNEL_FILELIST|$(abspath build/case_$(1).f)|' \
		-e 's|CHANNEL_TOP|channel_case_$(1)_formal|' \
		scripts/run_safety.tcl > build/case_$(1)_safety.tcl
	@set +e; \
	$(HWC) -f build/case_$(1)_safety.tcl > reports/case_$(1)_safety.log 2>&1; \
	status=$$?; cat reports/case_$(1)_safety.log; exit $$status
endef

define run_case_progress
	@mkdir -p reports build
	@{ \
		echo "+incdir+$(abspath env)"; \
		echo "$(abspath ../../../docs/examples/channel_modeling/generated/case_$(1).sv.anvil.sv)"; \
		echo "$(abspath env/channel_case_$(1)_formal.sv)"; \
	} > build/case_$(1).f
	@sed -e 's|CHANNEL_FILELIST|$(abspath build/case_$(1).f)|' \
		-e 's|CHANNEL_TOP|channel_case_$(1)_formal|' \
		scripts/run_progress.tcl > build/case_$(1)_progress.tcl
	@set +e; \
	$(HWC) -f build/case_$(1)_progress.tcl > reports/case_$(1)_progress.log 2>&1; \
	status=$$?; cat reports/case_$(1)_progress.log; exit $$status
endef

case_i:
	$(call run_case_safety,i)
case_ii:
	$(call run_case_safety,ii)
case_iii:
	$(call run_case_safety,iii)
case_iv:
	$(call run_case_safety,iv)

case_i_progress:
	$(call run_case_progress,i)
case_ii_progress:
	$(call run_case_progress,ii)
case_iii_progress:
	$(call run_case_progress,iii)
case_iv_progress:
	$(call run_case_progress,iv)

clean:
	rm -rf build reports
