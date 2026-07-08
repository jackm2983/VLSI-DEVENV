	imescale 1ns/1ps

module test_tb;
  initial begin
    $display("ASIC template testbench placeholder");
    $finish;
  end

  initial begin
    $dumpfile("test.vcd");
    $dumpvars(0, test_tb);
  end
endmodule
