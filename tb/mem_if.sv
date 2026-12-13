// The interface bundles the DUT pins; clocking blocks fix WHEN the testbench drives and samples
interface mem_if (input logic clk, input logic reset);
  logic [1:0] addr;
  logic       wr_en, rd_en;
  logic [7:0] wdata, rdata;

  clocking drv_cb @(posedge clk);          // used by the driver
    output addr, wr_en, rd_en, wdata;
    input  rdata;
  endclocking

  clocking mon_cb @(posedge clk);          // used by the monitor (inputs only)
    input addr, wr_en, rd_en, wdata, rdata;
  endclocking
endinterface
