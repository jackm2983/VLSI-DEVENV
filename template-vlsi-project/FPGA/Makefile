# path configuration
vivado_path ?= $(if $(VIVADO_PATH),$(VIVADO_PATH),/tools/xilinx/vivado/2024.2/bin/vivado)
repo_branch ?= main
tcl_build := scripts/vivado_build.tcl
tcl_export := scripts/vivado_export.tcl
REPO_ROOT := $(shell git rev-parse --show-toplevel 2>/dev/null || pwd)

ifeq ($(wildcard $(vivado_path)),)
  $(warning Vivado was not found at $(vivado_path); FPGA targets will be skipped until it is installed)
endif

# sim source discovery, mirrors ASIC/Makefile
RTL_SRCS := $(shell find rtl -type f \( -name '*.sv' -o -name '*.v' \))
INCLUDE_DIRS := $(sort $(dir $(shell find . -name '*.svh')))
RTL_DIRS := $(sort $(dir $(RTL_SRCS)))
LINT_INCLUDES := $(foreach dir, $(INCLUDE_DIRS) $(RTL_DIRS), -I$(realpath $(dir)))
SIMULATOR_RTL_SRCS := $(foreach src, $(RTL_SRCS), $(realpath $(src)))

SIM_DIR = ./sim
SIM_TESTS := $(sort \
	$(patsubst $(SIM_DIR)/%/,%,$(dir $(wildcard $(SIM_DIR)/*/*.sv))) \
	$(basename $(notdir $(wildcard $(SIM_DIR)/*.sv))))
SIMS := $(SIM_TESTS)
SIMULATOR_TESTBENCH_SRCS = $(if $(wildcard $(SIM_DIR)/$@/*.sv),*.sv,../$@.sv)

LINTER := verilator
SIMULATOR := verilator
SIMULATOR_ARGS := --binary --timing --trace --trace-structs \
	--trace-depth 1 --assert --timescale 1ns --Wno-fatal --Mdir verilator_lib
SIMULATOR_BINARY := ./verilator_lib/V*
ifdef ICARUS
SIMULATOR := iverilog
SIMULATOR_ARGS := -g2012
SIMULATOR_BINARY := a.out
endif

LINT_OPTS += --lint-only --timing $(LINT_INCLUDES)

GREEN = `tput setaf 2`
RED = `tput setaf 1`
BOLD = `tput bold`
RESET = `tput sgr0`

.PHONY: lint sim isim prep vivado-gui vivado-bitgen vivado-clean FORCE

# legacy simulator targets
lint:
	verilator --lint-only --timing -I"rtl" rtl/*.sv

## Verilator Simulation ###
sim: export CCACHE_DISABLE=1
sim: $(SIMS)

sim/%: FORCE
	@$(MAKE) -s $(subst /,, $(basename $*))

## Icarus Simulation ###
isim:
	@ICARUS=1 $(MAKE) sim

isim/%: FORCE
	@$(MAKE) -s ICARUS=1 sim/$*

.PHONY: $(SIMS)
$(SIMS):
	@mkdir -p $(SIM_DIR)/$@
	@printf "\n$(GREEN)$(BOLD) ----- Running Test: $@ ----- $(RESET)\n"
	@printf "\n$(BOLD) Building with $(SIMULATOR)... $(RESET)\n"
	@cd $(SIM_DIR)/$@;\
		$(SIMULATOR) $(SIMULATOR_ARGS) $(if $(filter verilator,$(SIMULATOR)),--top-module $@,) \
			$(SIMULATOR_RTL_SRCS) $(SIMULATOR_TESTBENCH_SRCS) $(LINT_INCLUDES) > build.log
	@printf "\n$(BOLD) Running... $(RESET)\n"
	@if cd $(SIM_DIR)/$@;\
		./$(SIMULATOR_BINARY) > results.log \
		&& ! grep -Eqi '(^|[[:space:]])(FAILED|FAIL:)' results.log; \
		then \
			printf "$(GREEN)PASSED $@$(RESET)\n"; \
		else \
			printf "$(RED)FAILED $@$(RESET)\n"; \
			cat results.log; \
		fi;

FORCE: ;

# workspace environment targets
prep:
	@mkdir -p rtl ip sim constraints
	@if [ -x "$(vivado_path)" ]; then \
		if [ -d "vivado_out" ]; then \
			$(vivado_path) -mode batch -source $(tcl_export); \
		else \
			echo "no vivado project found, nothing to prep"; \
		fi; \
	else \
		echo "Vivado not found at $(vivado_path); continuing"; \
	fi

# vivado execution targets
vivado-gui:
	@if [ -x "$(vivado_path)" ]; then \
		$(vivado_path) -mode tcl -source $(tcl_build) -tclargs gui; \
		echo "vivado closed, running prep export"; \
		$(MAKE) prep; \
	else \
		echo "Vivado not found at $(vivado_path)"; \
		false; \
	fi

vivado-bitgen:
	@if [ -x "$(vivado_path)" ]; then \
		$(vivado_path) -mode batch -source $(tcl_build) -tclargs batch; \
	else \
		echo "Vivado not found at $(vivado_path)"; \
		false; \
	fi

clean:
	rm -rf vivado_out build_output vivado*.log vivado*.jou .Xil/ obj_dir/ a.outexi
	@find sim -iname "*.vcd"  -exec rm -v {} \;
	@find sim -iname "a.out"  -exec rm -v {} \;
	@find sim -iname "*.log"  -exec rm -v {} \;
	@find sim -iname "obj_dir" -exec rm -rv {} \;