module tb_top;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import mem_pkg::*;

  bit clk, reset;
  always #5 clk = ~clk;                      // 10 ns clock

  initial begin
    reset = 1;
    #20 reset = 0;                           // hold reset for two clocks
  end

  mem_if intf (clk, reset);

  memory dut (
    .clk  (clk),          .reset(reset),
    .addr (intf.addr),    .wr_en(intf.wr_en), .rd_en(intf.rd_en),
    .wdata(intf.wdata),   .rdata(intf.rdata)
  );

  initial begin
    uvm_config_db#(virtual mem_if)::set(null, "*", "vif", intf);
    $dumpfile("dump.vcd"); $dumpvars;
    run_test("mem_wr_rd_test");              // pick another with +UVM_TESTNAME=mem_arb_test
  end
endmodule
