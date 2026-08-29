ANVIL_ROOT := ../../../anvil/complier/anvil
CASES := case_i case_ii case_iii case_iv
GENERATED := $(addprefix generated/,$(addsuffix .sv.anvil.sv,$(CASES)))

.PHONY: all clean inspect

all: $(GENERATED)

generated/%.sv.anvil.sv: %.anvil
	mkdir -p generated
	cd $(ANVIL_ROOT) && eval "$$(opam env)" && \
		dune exec anvil -- -o $(abspath generated/$*.sv) $(abspath $<)

inspect: all
	@for file in $(GENERATED); do \
		echo "$$file"; \
		grep -E -c '_valid|_ack|valid|ack' $$file; \
		grep -E -n 'logic .*\[[0-9]+:[0-9]+\].*\[[0-9]+:[0-9]+\]' $$file || true; \
	done

clean:
	$(RM) -r generated
