# FPGA template

This folder contains the FPGA-side starter project for RTL, simulation, IP, and Vivado build scripts.

## Prerequisites

- Install Vivado 2025.2 into WSL and make sure the binary is available on your PATH or update the vivado_path variable in the Makefile.
- The simulation targets can still be used without Vivado for RTL-only checks.

## Typical workflow

```bash
make update         # Pull the latest changes for the whole project repository.
make sim            # Run simulation checks with Verilator when available.
make vivado-gui     # Open the Vivado project GUI.
make vivado-bitgen  # Build the bitstream.
make push msg="..." # Push the entire project repository, not just this FPGA directory.
```

## Notes

- The FPGA flow expects files in rtl/, sim/, ip/, and scripts/.
- The push target stages and pushes the entire repository root detected by git so your ASIC, FPGA, and MagicAndSpice changes stay together.
- If Vivado is not installed, the simulation targets are still usable, but the Vivado-specific targets will fail clearly until the toolchain is available.

