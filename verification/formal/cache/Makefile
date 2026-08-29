HWC ?= ../../../../../compiler/build/hwc
ANVIL ?= ../../../tools/docker/vendor/anvil/anvil
FORMAL_TOOL ?= hwc
OSS_CAD_BIN ?= /home/geeth/tools/oss-cad-suite/bin
SBY ?= $(OSS_CAD_BIN)/sby
BREAK_MUEXC_CACHE_REQ ?= 0
BREAK_SCOREBOARD_SAME_LINE ?= 0
BREAK_EXCLUSIVE_OWNER ?= 0
BREAK_EXCLUSIVE_OWNER_ALT ?= 0
BREAK_SNOOP_ACK_MATCH ?= 0
BREAK_STALLED_OUTPUT_STABILITY ?= 0
BREAK_STALLED_OUTPUT_STABILITY_ALT ?= 0
BREAK_REQUEST_TYPE_FAIRNESS ?= 0
BREAK_WRITABLE_STATE_CHECK ?= 0
BREAK_WRITABLE_STATE_ALT ?= 0
BREAK_TRANSIENT_STATE_STABILITY ?= 0
BREAK_LATEST_COHERENT_WRITE ?= 0
BREAK_LATEST_COHERENT_WRITE_ALT ?= 0
BREAK_FAIRNESS ?= 0
BREAK_REQUEST_RESPONSE_PROGRESS ?= 0
BREAK_SCOREBOARD_SAME_LINE_ANVIL ?= 0
BREAK_EXCLUSIVE_OWNER_ANVIL ?= 0
BREAK_SNOOP_ACK_ORDER_ANVIL ?= 0
BREAK_STALLED_OUTPUT_STABILITY_ANVIL ?= 0
BREAK_TRANSIENT_STATE_ANVIL ?= 0
BREAK_WRITABLE_STATE_ANVIL ?= 0
BREAK_LATEST_WRITE_ANVIL ?= 0
BREAK_FAIRNESS_ANVIL ?= 0
BREAK_REQUEST_PROGRESS_ANVIL ?= 0

.PHONY: prove cover muexc muexc_anvil muexc_anvil_compiler_fault anvil_compiler_reports scoreboard scoreboard_anvil exclusive_owner exclusive_owner_alt exclusive_owner_anvil exclusive_owner_anvil_compiler_fault ack_match ack_order_anvil stability stability_alt stability_anvil stability_anvil_compiler_fault writable_state_anvil writable_state_anvil_compiler_fault latest_write_anvil latest_write_anvil_compiler_fault fairness fairness_hwc fairness_anvil request_progress_anvil type_fair writable_state writable_state_alt transient_state transient_state_anvil latest_write latest_write_alt request_progress reachability clean

define run_expected_anvil_rejection
	@mkdir -p reports
	@set +e; \
	$(ANVIL) -just-check $(1) \
		> $(abspath reports/$(2)) 2>&1; \
	status=$$?; \
	cat $(abspath reports/$(2)); \
	if [ $$status -eq 0 ]; then \
		echo "error: compiler fault was unexpectedly accepted"; \
		exit 1; \
	fi
endef

define run_anvil_acceptance
	@mkdir -p reports
	@set +e; \
	$(ANVIL) -just-check $(1) > reports/$(2) 2>&1; \
	status=$$?; \
	if [ $$status -eq 0 ]; then \
		echo "Anvil compilation accepted." >> reports/$(2); \
		echo "Source: $(1)" >> reports/$(2); \
	else \
		cat reports/$(2); \
		echo "error: expected Anvil compilation to succeed"; \
		exit $$status; \
	fi
endef

define run_safety_backend
	@variant=correct; \
	if [ "$(4)" = "1" ]; then variant=broken; fi; \
	if [ "$(FORMAL_TOOL)" = "yosys" ]; then \
		PATH="$(OSS_CAD_BIN):$$PATH" $(SBY) -f \
			-d report_sby/$(2)_$$variant $(3) $$variant; \
	elif [ "$(FORMAL_TOOL)" = "hwc" ]; then \
		$(MAKE) --no-print-directory $(1)_hwc; \
	else \
		echo "FORMAL_TOOL must be hwc or yosys"; \
		exit 2; \
	fi
endef

prove:
	./scripts/run_prove.sh

cover:
	./scripts/run_cover.sh

muexc:
ifeq ($(FORMAL_TOOL),yosys)
	@variant=correct; \
	if [ "$(BREAK_MUEXC_CACHE_REQ)" = "1" ]; then variant=broken; fi; \
	PATH="$(OSS_CAD_BIN):$$PATH" $(SBY) -f \
		-d report_sby/property1_$$variant \
		sby/property1_muexc.sby $$variant
else ifeq ($(FORMAL_TOOL),hwc)
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_MUEXC_CACHE_REQ)" = "1" ]; then \
			echo "+define+KILL_MUEXC_CACHE_REQ_ACCEPT"; \
		fi; \
		cat scripts/files_muexc.f; \
	} > ./files_muexc_run.f
	@sed 's|scripts/files_muexc\.f|./files_muexc_run.f|' scripts/run_muexc.tcl > ./run_muexc_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_MUEXC_CACHE_REQ)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_muexc_run.tcl > reports/property1_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_muexc_run.f ./run_muexc_run.tcl; \
	cat reports/property1_formal_$$name.log; \
	exit $$status
else
	@echo "FORMAL_TOOL must be hwc or yosys"
	@exit 2
endif

muexc_anvil:
	@mkdir -p reports
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property1/correct/directory.sv.anvil.sv"; \
		echo "env_anvil/directory_muexc_anvil.sv"; \
	} > ./files_muexc_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_muexc_anvil.tcl > reports/property1_anvil_formal_correct.log 2>&1; \
	status=$$?; \
	$(RM) ./files_muexc_anvil_run.f; \
	cat reports/property1_anvil_formal_correct.log; \
	exit $$status

muexc_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,env_anvil/__anvil/src/property1/broken/coherency/directory.anvil,property1_anvil_compiler_broken.log)

anvil_compiler_reports:
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property1/correct/coherency/directory.anvil,property1_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property2/correct/property2_scoreboard_coi.anvil,property2_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property2/broken/property2_scoreboard_coi.anvil,property2_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property3/correct/property3_owner_coi.anvil,property3_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property3/broken/property3_owner_coi.anvil,property3_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property4/correct/property4_ack_order_coi.anvil,property4_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property4/broken/property4_ack_order_coi.anvil,property4_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property5/correct/property5_stability_coi.anvil,property5_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property5/broken/property5_stability_coi.anvil,property5_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property5_write/correct/property5_write_state_coi.anvil,property5_write_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property5_write/broken/property5_write_state_coi.anvil,property5_write_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property6/correct/property6_transient_coi.anvil,property6_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property6/broken/property6_transient_coi.anvil,property6_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property7/correct/property7_latest_write_coi.anvil,property7_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property7/broken/property7_latest_write_coi.anvil,property7_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property8/correct/property8_fairness_coi.anvil,property8_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property8/broken/property8_fairness_coi.anvil,property8_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property10/correct/property10_progress_coi.anvil,property10_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,env_anvil/__anvil/src/property10/broken/property10_progress_coi.anvil,property10_anvil_compiler_broken.log)

scoreboard:
	$(call run_safety_backend,scoreboard,property2,sby/property2_scoreboard.sby,$(BREAK_SCOREBOARD_SAME_LINE))

scoreboard_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_SCOREBOARD_SAME_LINE)" = "1" ]; then \
			echo "+define+KILL_SCOREBOARD_SAME_LINE"; \
		fi; \
		cat scripts/files_scoreboard.f; \
	} > ./files_scoreboard_run.f
	@sed 's|scripts/files_scoreboard\.f|./files_scoreboard_run.f|' scripts/run_scoreboard.tcl > ./run_scoreboard_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_SCOREBOARD_SAME_LINE)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_scoreboard_run.tcl > reports/property2_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_scoreboard_run.f ./run_scoreboard_run.tcl; \
	cat reports/property2_formal_$$name.log; \
	exit $$status

scoreboard_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_SCOREBOARD_SAME_LINE_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property2/$$variant/property2_scoreboard_coi.sv.anvil.sv"; \
		echo "env_anvil/cache_system_scoreboard_anvil.sv"; \
	} > ./files_scoreboard_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_scoreboard_anvil.tcl > reports/property2_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_scoreboard_anvil_run.f; \
	cat reports/property2_anvil_formal_$$variant.log; \
	exit $$status

exclusive_owner_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_EXCLUSIVE_OWNER_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property3/$$variant/property3_owner_coi.sv.anvil.sv"; \
		echo "env_anvil/directory_owner_anvil.sv"; \
	} > ./files_exclusive_owner_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_exclusive_owner_anvil.tcl > reports/property3_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_exclusive_owner_anvil_run.f; \
	cat reports/property3_anvil_formal_$$variant.log; \
	exit $$status

exclusive_owner_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,env_anvil/__anvil/src/property3/compiler_rejected/property3_owner_compiler_fault.anvil,property3_anvil_compiler_rejected.log)

exclusive_owner:
	$(call run_safety_backend,exclusive_owner,property3,sby/property3_exclusive_owner.sby,$(BREAK_EXCLUSIVE_OWNER))

exclusive_owner_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_EXCLUSIVE_OWNER)" = "1" ]; then \
			echo "+define+KILL_EXCLUSIVE_OWNER"; \
		fi; \
		cat scripts/files_exclusive_owner.f; \
	} > ./files_exclusive_owner_run.f
	@sed 's|scripts/files_exclusive_owner\.f|./files_exclusive_owner_run.f|' scripts/run_exclusive_owner.tcl > ./run_exclusive_owner_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_EXCLUSIVE_OWNER)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_exclusive_owner_run.tcl > reports/property3_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_exclusive_owner_run.f ./run_exclusive_owner_run.tcl; \
	cat reports/property3_formal_$$name.log; \
	exit $$status

exclusive_owner_alt:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_EXCLUSIVE_OWNER_ALT)" = "1" ]; then \
			echo "+define+KILL_EXCLUSIVE_OWNER_RESTORE_SHARERS"; \
		fi; \
		cat scripts/files_exclusive_owner.f; \
	} > ./files_exclusive_owner_alt_run.f
	@sed 's|scripts/files_exclusive_owner\.f|./files_exclusive_owner_alt_run.f|' scripts/run_exclusive_owner.tcl > ./run_exclusive_owner_alt_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_EXCLUSIVE_OWNER_ALT)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_exclusive_owner_alt_run.tcl > reports/property3_formal_alt_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_exclusive_owner_alt_run.f ./run_exclusive_owner_alt_run.tcl; \
	cat reports/property3_formal_alt_$$name.log; \
	exit $$status

ack_match:
	$(call run_safety_backend,ack_match,property4,sby/property4_ack_match.sby,$(BREAK_SNOOP_ACK_MATCH))

ack_match_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_SNOOP_ACK_MATCH)" = "1" ]; then \
			echo "+define+KILL_SNOOP_ACK_MATCH"; \
		fi; \
		cat scripts/files_ack_match.f; \
	} > ./files_ack_match_run.f
	@sed 's|scripts/files_ack_match\.f|./files_ack_match_run.f|' scripts/run_ack_match.tcl > ./run_ack_match_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_SNOOP_ACK_MATCH)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_ack_match_run.tcl > reports/property4_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_ack_match_run.f ./run_ack_match_run.tcl; \
	cat reports/property4_formal_$$name.log; \
	exit $$status

ack_order_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_SNOOP_ACK_ORDER_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property4/$$variant/directory_ack_order.sv.anvil.sv"; \
		echo "env_anvil/directory_ack_order_anvil.sv"; \
	} > ./files_ack_order_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_ack_order_anvil.tcl > reports/property4_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_ack_order_anvil_run.f; \
	cat reports/property4_anvil_formal_$$variant.log; \
	exit $$status

# Property 8 is an HWC liveness run. SymbiYosys does not support the
# SVA liveness operators used by this property in the current flow.
fairness:
	@if [ "$(FORMAL_TOOL)" = "yosys" ]; then \
		echo "Property 8 request-arbitration fairness is HWC-only"; \
		exit 2; \
	elif [ "$(FORMAL_TOOL)" = "hwc" ]; then \
		$(MAKE) --no-print-directory fairness_hwc; \
	else echo "FORMAL_TOOL must be hwc or yosys"; exit 2; fi

fairness_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_FAIRNESS)" = "1" ]; then \
			echo "+define+KILL_FAIRNESS"; \
		fi; \
		cat scripts/files_fair.f; \
	} > ./files_fair_run.f
	@sed 's|scripts/files_fair\.f|./files_fair_run.f|' scripts/run_fair.tcl > ./run_fair_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_FAIRNESS)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_fair_run.tcl > reports/property8_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_fair_run.f ./run_fair_run.tcl; \
	cat reports/property8_formal_$$name.log; \
	exit $$status

stability:
	$(call run_safety_backend,stability,property5a,sby/property5a_stability.sby,$(BREAK_STALLED_OUTPUT_STABILITY))

stability_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_STALLED_OUTPUT_STABILITY)" = "1" ]; then \
			echo "+define+KILL_STALLED_OUTPUT_STABILITY"; \
		fi; \
		cat scripts/files_stability.f; \
	} > ./files_stability_run.f
	@sed 's|scripts/files_stability\.f|./files_stability_run.f|' scripts/run_stability.tcl > ./run_stability_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_STALLED_OUTPUT_STABILITY)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_stability_run.tcl > reports/property5_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_stability_run.f ./run_stability_run.tcl; \
	cat reports/property5_formal_$$name.log; \
	exit $$status

stability_alt:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_STALLED_OUTPUT_STABILITY_ALT)" = "1" ]; then \
			echo "+define+KILL_STALLED_OUTPUT_DROP_VALID"; \
		fi; \
		cat scripts/files_stability.f; \
	} > ./files_stability_alt_run.f
	@sed 's|scripts/files_stability\.f|./files_stability_alt_run.f|' scripts/run_stability.tcl > ./run_stability_alt_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_STALLED_OUTPUT_STABILITY_ALT)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_stability_alt_run.tcl > reports/property5_formal_alt_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_stability_alt_run.f ./run_stability_alt_run.tcl; \
	cat reports/property5_formal_alt_$$name.log; \
	exit $$status

stability_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_STALLED_OUTPUT_STABILITY_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property5/$$variant/channel_stability.sv.anvil.sv"; \
		echo "env_anvil/channel_stability_anvil.sv"; \
	} > ./files_stability_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_stability_anvil.tcl > reports/property5_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_stability_anvil_run.f; \
	cat reports/property5_anvil_formal_$$variant.log; \
	exit $$status

stability_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,env_anvil/__anvil/src/property5/compiler_rejected/property5_stability_compiler_fault.anvil,property5_anvil_compiler_rejected.log)

writable_state_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_WRITABLE_STATE_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property5_write/$$variant/write_state.sv.anvil.sv"; \
		echo "env_anvil/write_state_anvil.sv"; \
	} > ./files_write_state_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_write_state_anvil.tcl > reports/property5_write_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_write_state_anvil_run.f; \
	cat reports/property5_write_anvil_formal_$$variant.log; \
	exit $$status

writable_state_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,env_anvil/__anvil/src/property5_write/compiler_rejected/property5_write_compiler_fault.anvil,property5_write_anvil_compiler_rejected.log)

latest_write_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_LATEST_WRITE_ANVIL)" = "1" ]; then variant=broken; fi; \
	set +e; \
	PATH="$(OSS_CAD_BIN):$$PATH" $(SBY) -f \
		-d report_sby/property7_anvil_$$variant \
		sby/property7_anvil_$$variant.sby \
		> reports/property7_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	cat reports/property7_anvil_formal_$$variant.log; \
	exit $$status

latest_write_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,env_anvil/__anvil/src/property7/compiler_rejected/property7_latest_write_compiler_fault.anvil,property7_anvil_compiler_rejected.log)

fairness_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_FAIRNESS_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property8/$$variant/fairness.sv.anvil.sv"; \
		echo "env_anvil/fairness_anvil.sv"; \
	} > ./files_fairness_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_fairness_anvil.tcl > reports/property8_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_fairness_anvil_run.f; \
	cat reports/property8_anvil_formal_$$variant.log; \
	exit $$status

request_progress_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_REQUEST_PROGRESS_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property10/$$variant/request_progress.sv.anvil.sv"; \
		echo "env_anvil/request_progress_anvil.sv"; \
	} > ./files_request_progress_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_request_progress_anvil.tcl > reports/property10_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_request_progress_anvil_run.f; \
	cat reports/property10_anvil_formal_$$variant.log; \
	exit $$status

type_fair:
	@if [ "$(FORMAL_TOOL)" = "yosys" ]; then \
		echo "Property 9 weak fairness is HWC-only; see report_sby/property9_unsupported.log"; \
		exit 2; \
	elif [ "$(FORMAL_TOOL)" = "hwc" ]; then \
		$(MAKE) --no-print-directory type_fair_hwc; \
	else echo "FORMAL_TOOL must be hwc or yosys"; exit 2; fi

type_fair_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_REQUEST_TYPE_FAIRNESS)" = "1" ]; then \
			echo "+define+KILL_REQUEST_TYPE_FAIRNESS"; \
		fi; \
		cat scripts/files_type_fair.f; \
	} > ./files_type_fair_run.f
	@sed 's|scripts/files_type_fair\.f|./files_type_fair_run.f|' scripts/run_type_fair.tcl > ./run_type_fair_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_REQUEST_TYPE_FAIRNESS)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_type_fair_run.tcl > reports/property9_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_type_fair_run.f ./run_type_fair_run.tcl; \
	cat reports/property9_formal_$$name.log; \
	exit $$status

writable_state:
	$(call run_safety_backend,writable_state,property5b,sby/property5b_writable_state.sby,$(BREAK_WRITABLE_STATE_CHECK))

writable_state_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_WRITABLE_STATE_CHECK)" = "1" ]; then \
			echo "+define+KILL_WRITABLE_STATE_CHECK"; \
		fi; \
		cat scripts/files_writable_state.f; \
	} > ./files_writable_state_run.f
	@sed 's|scripts/files_writable_state\.f|./files_writable_state_run.f|' scripts/run_writable_state.tcl > ./run_writable_state_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_WRITABLE_STATE_CHECK)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_writable_state_run.tcl > reports/property5_write_state_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_writable_state_run.f ./run_writable_state_run.tcl; \
	cat reports/property5_write_state_formal_$$name.log; \
	exit $$status

writable_state_alt:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_WRITABLE_STATE_ALT)" = "1" ]; then \
			echo "+define+KILL_WRITABLE_STATE_ALLOW_SHARED"; \
		fi; \
		cat scripts/files_writable_state.f; \
	} > ./files_writable_state_alt_run.f
	@sed 's|scripts/files_writable_state\.f|./files_writable_state_alt_run.f|' scripts/run_writable_state.tcl > ./run_writable_state_alt_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_WRITABLE_STATE_ALT)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_writable_state_alt_run.tcl > reports/property5_write_state_formal_alt_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_writable_state_alt_run.f ./run_writable_state_alt_run.tcl; \
	cat reports/property5_write_state_formal_alt_$$name.log; \
	exit $$status

transient_state:
	$(call run_safety_backend,transient_state,property6,sby/property6_transient_state.sby,$(BREAK_TRANSIENT_STATE_STABILITY))

transient_state_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_TRANSIENT_STATE_STABILITY)" = "1" ]; then \
			echo "+define+KILL_TRANSIENT_STATE_STABILITY"; \
		fi; \
		cat scripts/files_transient_state.f; \
	} > ./files_transient_state_run.f
	@sed 's|scripts/files_transient_state\.f|./files_transient_state_run.f|' scripts/run_transient_state.tcl > ./run_transient_state_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_TRANSIENT_STATE_STABILITY)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_transient_state_run.tcl > reports/property6_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_transient_state_run.f ./run_transient_state_run.tcl; \
	cat reports/property6_formal_$$name.log; \
	exit $$status

transient_state_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_TRANSIENT_STATE_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+env_anvil"; \
		echo "+incdir+properties"; \
		echo "env_anvil/__anvil/__gen/property6/$$variant/property6_transient_coi.sv.anvil.sv"; \
		echo "env_anvil/transient_state_anvil.sv"; \
	} > ./files_transient_state_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_transient_state_anvil.tcl > reports/property6_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_transient_state_anvil_run.f; \
	cat reports/property6_anvil_formal_$$variant.log; \
	exit $$status

latest_write:
	$(call run_safety_backend,latest_write,property7,sby/property7_latest_write.sby,$(BREAK_LATEST_COHERENT_WRITE))

latest_write_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_LATEST_COHERENT_WRITE)" = "1" ]; then \
			echo "+define+KILL_LATEST_COHERENT_WRITE"; \
		fi; \
		cat scripts/files_latest_write.f; \
	} > ./files_latest_write_run.f
	@sed 's|scripts/files_latest_write\.f|./files_latest_write_run.f|' scripts/run_latest_write.tcl > ./run_latest_write_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_LATEST_COHERENT_WRITE)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_latest_write_run.tcl > reports/property7_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_latest_write_run.f ./run_latest_write_run.tcl; \
	cat reports/property7_formal_$$name.log; \
	exit $$status

latest_write_alt:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_LATEST_COHERENT_WRITE_ALT)" = "1" ]; then \
			echo "+define+KILL_LATEST_COHERENT_WRITE_STALE"; \
		fi; \
		cat scripts/files_latest_write.f; \
	} > ./files_latest_write_alt_run.f
	@sed 's|scripts/files_latest_write\.f|./files_latest_write_alt_run.f|' scripts/run_latest_write.tcl > ./run_latest_write_alt_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_LATEST_COHERENT_WRITE_ALT)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_latest_write_alt_run.tcl > reports/property7_formal_alt_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_latest_write_alt_run.f ./run_latest_write_alt_run.tcl; \
	cat reports/property7_formal_alt_$$name.log; \
	exit $$status

request_progress:
	@if [ "$(FORMAL_TOOL)" = "yosys" ]; then \
		echo "Property 10 unbounded progress is HWC-only; see report_sby/property10_unsupported.log"; \
		exit 2; \
	elif [ "$(FORMAL_TOOL)" = "hwc" ]; then \
		$(MAKE) --no-print-directory request_progress_hwc; \
	else echo "FORMAL_TOOL must be hwc or yosys"; exit 2; fi

request_progress_hwc:
	@mkdir -p reports
	@{ \
		if [ "$(BREAK_REQUEST_RESPONSE_PROGRESS)" = "1" ]; then \
			echo "+define+KILL_REQUEST_RESPONSE_PROGRESS"; \
		fi; \
		cat scripts/files_request_progress.f; \
	} > ./files_request_progress_run.f
	@sed 's|scripts/files_request_progress\.f|./files_request_progress_run.f|' scripts/run_request_progress.tcl > ./run_request_progress_run.tcl
	@set +e; \
	name=correct; \
	if [ "$(BREAK_REQUEST_RESPONSE_PROGRESS)" = "1" ]; then name=broken; fi; \
	$(HWC) -f ./run_request_progress_run.tcl > reports/property10_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_request_progress_run.f ./run_request_progress_run.tcl; \
	cat reports/property10_formal_$$name.log; \
	exit $$status

reachability:
ifeq ($(FORMAL_TOOL),yosys)
	@PATH="$(OSS_CAD_BIN):$$PATH" $(SBY) -f \
		-d report_sby/reachability sby/reachability.sby
else ifeq ($(FORMAL_TOOL),hwc)
	@mkdir -p reports
	@$(HWC) -f scripts/run_reachability.tcl > reports/reachability_cover.log 2>&1; \
	status=$$?; \
	cat reports/reachability_cover.log; \
	exit $$status
else
	@echo "FORMAL_TOOL must be hwc or yosys"
	@exit 2
endif

clean:
	rm -rf build
