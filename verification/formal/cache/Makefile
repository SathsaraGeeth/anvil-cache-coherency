HWC ?= ../../../tools/docker/vendor/hwc/hwc
ANVIL ?= ../../../tools/docker/vendor/anvil/anvil
FORMAL_TOOL ?= hwc
PROOF_BACKEND ?= bmc
OSS_CAD_BIN ?=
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

.PHONY: prove cover induction pdr muexc_induction muexc_pdr scoreboard_induction scoreboard_pdr exclusive_owner_induction exclusive_owner_pdr ack_match_induction ack_match_pdr stability_induction stability_pdr writable_state_induction writable_state_pdr transient_state_induction transient_state_pdr latest_write_induction latest_write_pdr fairness_bounded fairness_justice fairness_all muexc muexc_anvil muexc_anvil_compiler_fault anvil_compiler_reports scoreboard scoreboard_anvil exclusive_owner exclusive_owner_alt exclusive_owner_anvil exclusive_owner_anvil_compiler_fault ack_match ack_order_anvil stability stability_alt stability_anvil stability_anvil_compiler_fault writable_state writable_state_alt writable_state_anvil writable_state_anvil_compiler_fault latest_write_anvil latest_write_anvil_compiler_fault fairness fairness_hwc fairness_anvil request_progress_anvil type_fair transient_state transient_state_anvil latest_write latest_write_alt request_progress reachability clean

define run_expected_anvil_rejection
	@mkdir -p reports
	@set +e; \
	$(ANVIL) -verbose -json -just-check $(1) > $(abspath reports/hwc/$(2)) 2>&1; \
	cat $(abspath reports/hwc/$(2)); \
	if ! grep -q '"success":false' $(abspath reports/hwc/$(2)); then \
		echo "error: compiler fault was unexpectedly accepted"; \
		exit 1; \
	fi
endef

define run_anvil_acceptance
	@mkdir -p reports
	@set +e; \
	$(ANVIL) -just-check $(1) > reports/hwc/$(2) 2>&1; \
	status=$$?; \
	if [ $$status -eq 0 ]; then \
		echo "Anvil compilation accepted." >> reports/hwc/$(2); \
		echo "Source: $(1)" >> reports/hwc/$(2); \
	else \
		cat reports/hwc/$(2); \
		echo "error: expected Anvil compilation to succeed"; \
		exit $$status; \
	fi
endef

define run_safety_backend
	@variant=correct; \
	if [ "$(4)" = "1" ]; then variant=broken; fi; \
	if [ "$(PROOF_BACKEND)" = "kind" ]; then \
		if [ "$(FORMAL_TOOL)" != "yosys" ]; then \
			echo "k-induction requires FORMAL_TOOL=yosys"; exit 2; \
		fi; \
		if [ "$(4)" != "0" ]; then \
			echo "k-induction targets the correct RTL only"; exit 2; \
		fi; \
		OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh $(2); \
	elif [ "$(PROOF_BACKEND)" = "pdr" ]; then \
		if [ "$(FORMAL_TOOL)" != "hwc" ]; then \
			echo "PDR requires FORMAL_TOOL=hwc"; exit 2; \
		fi; \
		if [ "$(4)" != "0" ]; then \
			echo "PDR targets the correct RTL only"; exit 2; \
		fi; \
		HWC="$(HWC)" ./scripts/run_hwc_pdr.sh $(2); \
	elif [ "$(PROOF_BACKEND)" != "bmc" ]; then \
		echo "PROOF_BACKEND must be bmc, kind, or pdr"; exit 2; \
	elif [ "$(FORMAL_TOOL)" = "yosys" ]; then \
		PATH="$(OSS_CAD_BIN):$$PATH" $(SBY) -f \
			-d reports/sby/$(2)_$$variant $(3) $$variant; \
	elif [ "$(FORMAL_TOOL)" = "hwc" ]; then \
		$(MAKE) --no-print-directory $(1)_hwc; \
	else \
		echo "FORMAL_TOOL must be hwc or yosys"; \
		exit 2; \
	fi
endef

prove:
	./scripts/run_prove.sh

# Unbounded safety proofs with SymbiYosys k-induction.  This covers the eight
# SV safety COI models (Properties 1--7, with Properties 5a and 5b separate).
induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh

# HWC's PDR backend implements IC3/PDR for unbounded safety proofs.
pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh

muexc_induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property1

muexc_pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property1

scoreboard_induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property2

scoreboard_pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property2

exclusive_owner_induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property3

exclusive_owner_pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property3

ack_match_induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property4

ack_match_pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property4

stability_induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property5a

stability_pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property5a

writable_state_induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property5b

writable_state_pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property5b

transient_state_induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property6

transient_state_pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property6

latest_write_induction:
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property7

latest_write_pdr:
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property7

# Safety approximation of Property 8: every continuously pending request is
# serviced within eight cycles. This is not the full temporal fairness proof.
fairness_bounded:
	@if [ "$(FORMAL_TOOL)" != "yosys" ]; then \
		echo "bounded Property 8 checks require FORMAL_TOOL=yosys"; exit 2; \
	fi
	@if [ "$(PROOF_BACKEND)" != "bmc" ] && [ "$(PROOF_BACKEND)" != "kind" ] && [ "$(PROOF_BACKEND)" != "pdr" ]; then \
		echo "PROOF_BACKEND must be bmc, kind, or pdr"; exit 2; \
	fi
	@backend="$(PROOF_BACKEND)"; \
	if [ "$$backend" = "bmc" ]; then \
		if [ "$(BREAK_FAIRNESS)" = "1" ]; then backend=bmc_broken; else backend=bmc_correct; fi; \
	elif [ "$(BREAK_FAIRNESS)" != "0" ]; then \
		echo "bounded k-induction and PDR target the correct RTL only"; exit 2; \
	fi; \
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_property8_bounded_sby.sh "$$backend"

fairness_justice:
	@if [ "$(PROOF_BACKEND)" != "liveness" ]; then \
		echo "Property 8 justice requires PROOF_BACKEND=liveness"; exit 2; \
	fi
	HWC="$(HWC)" ./scripts/run_fairness_justice.sh

fairness_all:
	@if [ "$(PROOF_BACKEND)" != "liveness" ]; then \
		echo "Property 8 fairness fault requires PROOF_BACKEND=liveness"; exit 2; \
	fi
	HWC="$(HWC)" FAIRNESS_FAULT=fairness ./scripts/run_fairness_justice.sh

cover:
	./scripts/run_cover.sh

muexc:
ifeq ($(PROOF_BACKEND),kind)
	@if [ "$(FORMAL_TOOL)" != "yosys" ]; then \
		echo "k-induction requires FORMAL_TOOL=yosys"; exit 2; \
	fi
	@if [ "$(BREAK_MUEXC_CACHE_REQ)" != "0" ]; then \
		echo "k-induction targets the correct RTL only"; exit 2; \
	fi
	OSS_CAD_BIN="$(OSS_CAD_BIN)" ./scripts/run_sby_induction.sh property1
else ifeq ($(PROOF_BACKEND),pdr)
	@if [ "$(FORMAL_TOOL)" != "hwc" ]; then \
		echo "PDR requires FORMAL_TOOL=hwc"; exit 2; \
	fi
	@if [ "$(BREAK_MUEXC_CACHE_REQ)" != "0" ]; then \
		echo "PDR targets the correct RTL only"; exit 2; \
	fi
	HWC="$(HWC)" ./scripts/run_hwc_pdr.sh property1
else ifeq ($(PROOF_BACKEND),bmc)
ifeq ($(FORMAL_TOOL),yosys)
	@variant=correct; \
	if [ "$(BREAK_MUEXC_CACHE_REQ)" = "1" ]; then variant=broken; fi; \
	PATH="$(OSS_CAD_BIN):$$PATH" $(SBY) -f \
		-d reports/sby/property1_$$variant \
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
	$(HWC) -f ./run_muexc_run.tcl > reports/hwc/property1_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_muexc_run.f ./run_muexc_run.tcl; \
	cat reports/hwc/property1_formal_$$name.log; \
	exit $$status
else
	@echo "FORMAL_TOOL must be hwc or yosys"
	@exit 2
endif
else
	@echo "PROOF_BACKEND must be bmc, kind, or pdr"
	@exit 2
endif

muexc_anvil:
	@mkdir -p reports
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property1_muexc/anvil"; \
		echo "property1_muexc/anvil/generated/variants/correct/directory.sv.anvil.sv"; \
		echo "property1_muexc/anvil/harness.sv"; \
	} > ./files_muexc_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_muexc_anvil.tcl > reports/hwc/property1_anvil_formal_correct.log 2>&1; \
	status=$$?; \
	$(RM) ./files_muexc_anvil_run.f; \
	cat reports/hwc/property1_anvil_formal_correct.log; \
	exit $$status

muexc_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,property1_muexc/anvil/source/variants/broken/coherency/directory.anvil,property1_anvil_compiler_broken.log)

anvil_compiler_reports:
	$(call run_anvil_acceptance,property1_muexc/anvil/source/variants/correct/coherency/directory.anvil,property1_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property2_scoreboard/anvil/source/variants/correct/property2_scoreboard_coi.anvil,property2_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property2_scoreboard/anvil/source/variants/broken/property2_scoreboard_coi.anvil,property2_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,property3_exclusive_owner/anvil/source/variants/correct/property3_owner_coi.anvil,property3_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property3_exclusive_owner/anvil/source/variants/broken/property3_owner_coi.anvil,property3_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,property4_ack_match/anvil/source/variants/correct/property4_ack_order_coi.anvil,property4_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property4_ack_match/anvil/source/variants/broken/property4_ack_order_coi.anvil,property4_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,property5a_stability/anvil/source/variants/correct/property5_stability_coi.anvil,property5_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property5a_stability/anvil/source/variants/broken/property5_stability_coi.anvil,property5_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,property5b_writable_state/anvil/source/variants/correct/property5_write_state_coi.anvil,property5_write_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property5b_writable_state/anvil/source/variants/broken/property5_write_state_coi.anvil,property5_write_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,property6_transient_state/anvil/source/variants/correct/property6_transient_coi.anvil,property6_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property6_transient_state/anvil/source/variants/broken/property6_transient_coi.anvil,property6_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,property7_latest_write/anvil/source/variants/correct/property7_latest_write_coi.anvil,property7_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property7_latest_write/anvil/source/variants/broken/property7_latest_write_coi.anvil,property7_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,property8_fairness/anvil/source/variants/correct/property8_fairness_coi.anvil,property8_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property8_fairness/anvil/source/variants/broken/property8_fairness_coi.anvil,property8_anvil_compiler_broken.log)
	$(call run_anvil_acceptance,property10_request_progress/anvil/source/variants/correct/property10_progress_coi.anvil,property10_anvil_compiler_correct.log)
	$(call run_anvil_acceptance,property10_request_progress/anvil/source/variants/broken/property10_progress_coi.anvil,property10_anvil_compiler_broken.log)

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
	$(HWC) -f ./run_scoreboard_run.tcl > reports/hwc/property2_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_scoreboard_run.f ./run_scoreboard_run.tcl; \
	cat reports/hwc/property2_formal_$$name.log; \
	exit $$status

scoreboard_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_SCOREBOARD_SAME_LINE_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property2_scoreboard/anvil"; \
		echo "property2_scoreboard/anvil/generated/variants/$$variant/property2_scoreboard_coi.sv.anvil.sv"; \
		echo "property2_scoreboard/anvil/harness.sv"; \
	} > ./files_scoreboard_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_scoreboard_anvil.tcl > reports/hwc/property2_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_scoreboard_anvil_run.f; \
	cat reports/hwc/property2_anvil_formal_$$variant.log; \
	exit $$status

exclusive_owner_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_EXCLUSIVE_OWNER_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property3_exclusive_owner/anvil"; \
		echo "property3_exclusive_owner/anvil/generated/variants/$$variant/property3_owner_coi.sv.anvil.sv"; \
		echo "property3_exclusive_owner/anvil/harness.sv"; \
	} > ./files_exclusive_owner_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_exclusive_owner_anvil.tcl > reports/hwc/property3_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_exclusive_owner_anvil_run.f; \
	cat reports/hwc/property3_anvil_formal_$$variant.log; \
	exit $$status

exclusive_owner_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,property3_exclusive_owner/anvil/source/variants/compiler_rejected/property3_owner_compiler_fault.anvil,property3_anvil_compiler_rejected.log)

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
	$(HWC) -f ./run_exclusive_owner_run.tcl > reports/hwc/property3_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_exclusive_owner_run.f ./run_exclusive_owner_run.tcl; \
	cat reports/hwc/property3_formal_$$name.log; \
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
	$(HWC) -f ./run_exclusive_owner_alt_run.tcl > reports/hwc/property3_formal_alt_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_exclusive_owner_alt_run.f ./run_exclusive_owner_alt_run.tcl; \
	cat reports/hwc/property3_formal_alt_$$name.log; \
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
	$(HWC) -f ./run_ack_match_run.tcl > reports/hwc/property4_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_ack_match_run.f ./run_ack_match_run.tcl; \
	cat reports/hwc/property4_formal_$$name.log; \
	exit $$status

ack_order_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_SNOOP_ACK_ORDER_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property4_ack_match/anvil"; \
		echo "property4_ack_match/anvil/generated/variants/$$variant/directory_ack_order.sv.anvil.sv"; \
		echo "property4_ack_match/anvil/harness.sv"; \
	} > ./files_ack_order_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_ack_order_anvil.tcl > reports/hwc/property4_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_ack_order_anvil_run.f; \
	cat reports/hwc/property4_anvil_formal_$$variant.log; \
	exit $$status

# Property 8 is an HWC liveness run. SymbiYosys does not support the
# SVA liveness operators used by this property in the current flow.
fairness:
	@if [ "$(PROOF_BACKEND)" != "liveness" ]; then \
		echo "unbounded Property 8 fairness requires PROOF_BACKEND=liveness"; exit 2; \
	elif [ "$(FORMAL_TOOL)" = "yosys" ]; then \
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
	$(HWC) -f ./run_fair_run.tcl > reports/hwc/property8_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_fair_run.f ./run_fair_run.tcl; \
	cat reports/hwc/property8_formal_$$name.log; \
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
	$(HWC) -f ./run_stability_run.tcl > reports/hwc/property5_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_stability_run.f ./run_stability_run.tcl; \
	cat reports/hwc/property5_formal_$$name.log; \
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
	$(HWC) -f ./run_stability_alt_run.tcl > reports/hwc/property5_formal_alt_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_stability_alt_run.f ./run_stability_alt_run.tcl; \
	cat reports/hwc/property5_formal_alt_$$name.log; \
	exit $$status

stability_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_STALLED_OUTPUT_STABILITY_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property5a_stability/anvil"; \
		echo "property5a_stability/anvil/generated/variants/$$variant/channel_stability.sv.anvil.sv"; \
		echo "property5a_stability/anvil/harness.sv"; \
	} > ./files_stability_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_stability_anvil.tcl > reports/hwc/property5_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_stability_anvil_run.f; \
	cat reports/hwc/property5_anvil_formal_$$variant.log; \
	exit $$status

stability_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,property5a_stability/anvil/source/variants/compiler_rejected/property5_stability_compiler_fault.anvil,property5_anvil_compiler_rejected.log)

writable_state_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_WRITABLE_STATE_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property5b_writable_state/anvil"; \
		echo "property5b_writable_state/anvil/generated/variants/$$variant/write_state.sv.anvil.sv"; \
		echo "property5b_writable_state/anvil/harness.sv"; \
	} > ./files_write_state_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_write_state_anvil.tcl > reports/hwc/property5_write_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_write_state_anvil_run.f; \
	cat reports/hwc/property5_write_anvil_formal_$$variant.log; \
	exit $$status

writable_state_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,property5b_writable_state/anvil/source/variants/compiler_rejected/property5_write_compiler_fault.anvil,property5_write_anvil_compiler_rejected.log)

latest_write_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_LATEST_WRITE_ANVIL)" = "1" ]; then variant=broken; fi; \
	set +e; \
	PATH="$(OSS_CAD_BIN):$$PATH" $(SBY) -f \
		-d reports/sby/property7_anvil_$$variant \
		sby/property7_anvil_$$variant.sby \
		> reports/hwc/property7_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	cat reports/hwc/property7_anvil_formal_$$variant.log; \
	exit $$status

latest_write_anvil_compiler_fault:
	$(call run_expected_anvil_rejection,property7_latest_write/anvil/source/variants/compiler_rejected/property7_latest_write_compiler_fault.anvil,property7_anvil_compiler_rejected.log)

fairness_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_FAIRNESS_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property8_fairness/anvil"; \
		echo "property8_fairness/anvil/generated/variants/$$variant/fairness.sv.anvil.sv"; \
		echo "property8_fairness/anvil/harness.sv"; \
	} > ./files_fairness_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_fairness_anvil.tcl > reports/hwc/property8_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_fairness_anvil_run.f; \
	cat reports/hwc/property8_anvil_formal_$$variant.log; \
	exit $$status

request_progress_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_REQUEST_PROGRESS_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property10_request_progress/anvil"; \
		echo "property10_request_progress/anvil/generated/variants/$$variant/request_progress.sv.anvil.sv"; \
		echo "property10_request_progress/anvil/harness.sv"; \
	} > ./files_request_progress_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_request_progress_anvil.tcl > reports/hwc/property10_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_request_progress_anvil_run.f; \
	cat reports/hwc/property10_anvil_formal_$$variant.log; \
	exit $$status

type_fair:
	@if [ "$(PROOF_BACKEND)" != "liveness" ]; then \
		echo "Property 9 requires PROOF_BACKEND=liveness"; exit 2; \
	elif [ "$(FORMAL_TOOL)" = "yosys" ]; then \
		echo "Property 9 weak fairness is HWC-only; see reports/sby/property9_unsupported.log"; \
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
	$(HWC) -f ./run_type_fair_run.tcl > reports/hwc/property9_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_type_fair_run.f ./run_type_fair_run.tcl; \
	cat reports/hwc/property9_formal_$$name.log; \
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
	$(HWC) -f ./run_writable_state_run.tcl > reports/hwc/property5_write_state_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_writable_state_run.f ./run_writable_state_run.tcl; \
	cat reports/hwc/property5_write_state_formal_$$name.log; \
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
	$(HWC) -f ./run_writable_state_alt_run.tcl > reports/hwc/property5_write_state_formal_alt_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_writable_state_alt_run.f ./run_writable_state_alt_run.tcl; \
	cat reports/hwc/property5_write_state_formal_alt_$$name.log; \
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
	$(HWC) -f ./run_transient_state_run.tcl > reports/hwc/property6_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_transient_state_run.f ./run_transient_state_run.tcl; \
	cat reports/hwc/property6_formal_$$name.log; \
	exit $$status

transient_state_anvil:
	@mkdir -p reports
	@variant=correct; \
	if [ "$(BREAK_TRANSIENT_STATE_ANVIL)" = "1" ]; then variant=broken; fi; \
	{ \
		echo "+define+FORMAL"; \
		echo "+incdir+property6_transient_state/anvil"; \
		echo "property6_transient_state/anvil/generated/variants/$$variant/property6_transient_coi.sv.anvil.sv"; \
		echo "property6_transient_state/anvil/harness.sv"; \
	} > ./files_transient_state_anvil_run.f; \
	set +e; \
	$(HWC) -f scripts/run_transient_state_anvil.tcl > reports/hwc/property6_anvil_formal_$$variant.log 2>&1; \
	status=$$?; \
	$(RM) ./files_transient_state_anvil_run.f; \
	cat reports/hwc/property6_anvil_formal_$$variant.log; \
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
	$(HWC) -f ./run_latest_write_run.tcl > reports/hwc/property7_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_latest_write_run.f ./run_latest_write_run.tcl; \
	cat reports/hwc/property7_formal_$$name.log; \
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
	$(HWC) -f ./run_latest_write_alt_run.tcl > reports/hwc/property7_formal_alt_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_latest_write_alt_run.f ./run_latest_write_alt_run.tcl; \
	cat reports/hwc/property7_formal_alt_$$name.log; \
	exit $$status

request_progress:
	@if [ "$(PROOF_BACKEND)" != "liveness" ]; then \
		echo "Property 10 requires PROOF_BACKEND=liveness"; exit 2; \
	elif [ "$(FORMAL_TOOL)" = "yosys" ]; then \
		echo "Property 10 unbounded progress is HWC-only; see reports/sby/property10_unsupported.log"; \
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
	$(HWC) -f ./run_request_progress_run.tcl > reports/hwc/property10_formal_$$name.log 2>&1; \
	status=$$?; \
	rm -f ./files_request_progress_run.f ./run_request_progress_run.tcl; \
	cat reports/hwc/property10_formal_$$name.log; \
	exit $$status

reachability:
ifeq ($(FORMAL_TOOL),yosys)
	@PATH="$(OSS_CAD_BIN):$$PATH" $(SBY) -f \
		-d reports/sby/reachability sby/reachability.sby
else ifeq ($(FORMAL_TOOL),hwc)
	@mkdir -p reports
	@$(HWC) -f scripts/run_reachability.tcl > reports/hwc/reachability_cover.log 2>&1; \
	status=$$?; \
	cat reports/hwc/reachability_cover.log; \
	exit $$status
else
	@echo "FORMAL_TOOL must be hwc or yosys"
	@exit 2
endif

clean:
	rm -rf build
