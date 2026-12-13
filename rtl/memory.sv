// A tiny 4-location, 8-bit memory: the design under test (DUT)
module memory (
  input  logic       clk,
  input  logic       reset,
  input  logic [1:0] addr,
  input  logic       wr_en,
  input  logic       rd_en,
  input  logic [7:0] wdata,
  output logic [7:0] rdata
);
  logic [7:0] mem [4];

  always_ff @(posedge clk) begin
    if (reset) begin
      foreach (mem[i]) mem[i] <= 8'h00;
      rdata <= 8'h00;
    end else begin
`ifdef PLANT_BUG
      if (wr_en && addr != 3) mem[addr] <= wdata;   // Part 2 planted bug: address 3 is never written
`else
      if (wr_en) mem[addr] <= wdata;   // write: stored on the clock edge
`endif
      if (rd_en) rdata     <= mem[addr]; // read: data appears after the clock edge
    end
  end
endmodule
