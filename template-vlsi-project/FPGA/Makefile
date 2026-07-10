# path configuration
vivado_path ?= $(if $(VIVADO_PATH),$(VIVADO_PATH),/tools/xilinx/vivado/2024.2/bin/vivado)
repo_branch ?= main
tcl_build := scripts/vivado_build.tcl
tcl_export := scripts/vivado_export.tcl
REPO_ROOT := $(shell git rev-parse --show-toplevel 2>/dev/null || pwd)

ifeq ($(wildcard $(vivado_path)),)
  $(warning Vivado was not found at $(vivado_path); FPGA targets will be skipped until it is installed)
endif

.phony: lint sim isim prep vivado-gui vivado-bitgen vivado-clean

# legacy simulator targets
lint:
	verilator --lint-only --timing -I"rtl" rtl/*.sv

sim:
	@if [ -d "sim" ] && find sim -name '*.sv' -o -name '*.v' | grep -q .; then \
		verilator --timing --trace --binary sim/**/*.sv -I"rtl" 2>/dev/null || verilator --timing --trace --binary $(shell find sim -name '*.sv' -o -name '*.v') -I"rtl"; \
		./obj_dir/V*; \
	else \
		echo "No FPGA simulation sources found under sim/"; \
	fi

isim:
	@if [ -d "sim" ] && find sim -name '*.sv' -o -name '*.v' | grep -q .; then \
		iverilog -g2012 rtl/*.sv $(shell find sim -name '*.sv' -o -name '*.v'); \
		./a.out; \
	else \
		echo "No FPGA simulation sources found under sim/"; \
	fi

# workspace environment targets
prep:
	@mkdir -p rtl ip sim/tb_design constraints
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

vivado-clean:
	rm -rf vivado_out build_output vivado*.log vivado*.jou .Xil/ obj_dir/ a.out