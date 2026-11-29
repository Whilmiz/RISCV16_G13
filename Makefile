# RV16 project - Group G13 / Task T13 (forward_unit, wb_mux)
# Layout (handbook 5.3):  include/rv16_defs.vh   rtl/<module>.v   tb/tb_<module>.v
#
#   make test    compile and run every unit testbench (handbook 5.2-4)
#   make lint    verilator --lint-only -Wall on every RTL file (handbook 5.1-8)
#   make synth   Yosys LUT/FF/latch report for Artix-7 (rough stand-in for Vivado)
#   make wave    open the forward_unit VCD in GTKWave (if installed)
#   make clean

MODULES := forward_unit wb_mux

IVERILOG ?= iverilog
VVP      ?= vvp
VERILATOR?= verilator
YOSYS    ?= yosys

INC      := include
BUILD    := build

.PHONY: all test lint synth wave clean $(addprefix test_,$(MODULES)) $(addprefix lint_,$(MODULES)) $(addprefix synth_,$(MODULES))

all: test

test: $(addprefix test_,$(MODULES))
	@echo "All unit testbenches passed."

# Compile, run from build/ so the VCD lands there, fail the make if the
# testbench does not print PASS (or prints FAIL).
$(addprefix test_,$(MODULES)): test_%: rtl/%.v tb/tb_%.v $(INC)/rv16_defs.vh
	@mkdir -p $(BUILD)
	$(IVERILOG) -g2005 -I $(INC) -o $(BUILD)/sim_$* tb/tb_$*.v rtl/$*.v
	@cd $(BUILD) && $(VVP) sim_$* | tee $*.log
	@grep -qx "PASS" $(BUILD)/$*.log && ! grep -q "^FAIL" $(BUILD)/$*.log \
	  || { echo "*** $* testbench FAILED"; exit 1; }

lint: $(addprefix lint_,$(MODULES))

$(addprefix lint_,$(MODULES)): lint_%: rtl/%.v $(INC)/rv16_defs.vh
	$(VERILATOR) --lint-only -Wall -I$(INC) rtl/$*.v

synth: $(addprefix synth_,$(MODULES))

$(addprefix synth_,$(MODULES)): synth_%: rtl/%.v $(INC)/rv16_defs.vh
	@mkdir -p $(BUILD)
	$(YOSYS) -p "read_verilog -I$(INC) rtl/$*.v; synth_xilinx -top $* -family xc7; stat" \
	  > $(BUILD)/synth_$*.log 2>&1
	@echo "== $* =="; \
	  grep -E "^\s+(LUT[0-9]|FD[A-Z]*|LD[A-Z]*|CARRY4)\s" $(BUILD)/synth_$*.log | sort -u; \
	  grep -E "Estimated number of LCs" $(BUILD)/synth_$*.log | tail -1; \
	  if grep -qE "^\s+(LDCE|LDPE|LDC|LDP|\$$_?DLATCH[A-Z0-9_]*|\$$dlatch)\s" $(BUILD)/synth_$*.log; \
	  then echo "WARNING: latch found"; else echo "latches: 0"; fi

wave: test_forward_unit
	gtkwave $(BUILD)/tb_forward_unit.vcd &

clean:
	rm -rf $(BUILD) *.vcd sim_* obj_dir
