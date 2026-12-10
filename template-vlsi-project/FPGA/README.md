# FPGA template

This folder contains the FPGA-side starter project for RTL, simulation, IP, and Vivado build scripts.

## Prerequisites

- Install Vivado 2024.2 into WSL and make sure the binary is available on your PATH or update the vivado_path variable in the Makefile.
- The simulation targets can still be used without Vivado for RTL-only checks.

## Typical workflow

```bash
git pull
make sim            # Run simulation checks with Verilator when available.
make vivado-gui     # Open the Vivado project GUI.
make vivado-bitgen  # Build the bitstream.
make prep           # Prepare for push: move Vivado project files into git tracked folders.
git add .
git commit -m "your message"
git push
make clean          # Delete all verilator and vivado files leaving only rtl.
```

## Notes

- The FPGA flow expects files in rtl/, sim/, ip/, and scripts/. Testbenches can be placed in sim/<test>.sv or sim/<test>/*.sv; their top module should be named <test>.
- `make sim` compiles the RTL with each testbench and runs the discovered tests. If the testbench uses `$dumpfile` and `$dumpvars`, its VCD is written in sim/<test>/ for viewing in VaporView.
- Use `make prep` to clean and export the Vivado project before committing and pushing. It also automatically runs when you close Vivado.
- If Vivado is not installed, the simulation targets are still usable, but the Vivado-specific targets will fail clearly until the toolchain is available.
- `make prep` will not delete files from version tracked folders automatically when they are deleted in Vivado. You will have to delete stale files by hand.

