# path configuration
vivado_path ?= /tools/xilinx/vivado/2025.2/bin/vivado
repo_branch ?= main
tcl_build := scripts/vivado_build.tcl
tcl_export := scripts/vivado_export.tcl

.phony: lint sim isim update push vivado-gui vivado-bitgen vivado-clean

# legacy simulator targets
lint:
	verilator --lint-only --timing -I"rtl" rtl/*.sv

sim:
	verilator --timing --trace --binary sim/tb_design/*.sv -I"rtl"
	./obj_dir/V*

isim:
	iverilog -g2012 rtl/*.sv sim/tb_design/*.sv
	./a.out

# workspace environment targets
update: vivado-clean
	git pull origin $(repo_branch)

push:
	@if [ -z "$(msg)" ]; then \
		echo "error: provide a commit message. example: make push msg=\"your message\""; \
		exit 1; \
	fi
	$(vivado_path) -mode batch -source $(tcl_export) || echo "no active project to export"
	git add rtl/ sim/ ip/ scripts/ Makefile
	git commit -m "$(msg)"
	git push origin $(repo_branch)

# vivado execution targets
vivado-gui:
	$(vivado_path) -mode tcl -source $(tcl_build) -tclargs gui

vivado-bitgen:
	$(vivado_path) -mode batch -source $(tcl_build) -tclargs batch

vivado-clean:
	rm -rf vivado_out build_output vivado*.log vivado*.jou .Xil/ obj_dir/ a.out