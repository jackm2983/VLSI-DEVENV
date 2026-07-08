`ifndef GATELEVEL_VH
`define GATELEVEL_VH

// Placeholder gate-level header for the ASIC template.
// The PDK includes are optional; they are only used when the PDK files are present.
`ifdef SKY130_PDK_AVAILABLE
`include "libs.ref/sky130_fd_sc_hd/verilog/primitives.v"
`include "libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v"
`endif

`endif
