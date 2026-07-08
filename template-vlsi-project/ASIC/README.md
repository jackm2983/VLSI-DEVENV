# ASIC template

This folder contains the ASIC-side starter project for RTL, simulation, synthesis, and layout-related assets.

## Layout

- rtl/ holds SystemVerilog or Verilog source files.
- sim/ contains testbench directories and their associated files.
- scripts/ contains helper scripts such as WNS extraction.
- synth/ is the place for synthesis outputs.
- macros/ is the place for GDS/LEF or other layout collateral.

## Typical workflow

```bash
make lint          # Run Verilator linting over the RTL tree.
make sim           # Run all available simulation testbenches.
make sim/test      # Run a specific simulation directory such as sim/test.
make openlane      # Run full Openlane synthesis.
make showchip      # Open the klayout of the synthesized design.
make find_wns      # Run the timing helper script for WNS analysis.
```

## Notes

- The current template uses a simple sim/test/test_tb.sv placeholder so the simulation flow has a working starting point.
- The example simulation target expects the testbench file under sim/test/.
- If you add OpenLane or layout flow files, place generated GDS/LEF output in macros/.
