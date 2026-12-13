// Scoreboard: is the DUT right?
class mem_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(mem_scoreboard)
  uvm_analysis_imp #(mem_seq_item, mem_scoreboard) item_collected_export;
  bit [7:0] ref_mem [4];          // our own model of what the memory should hold
  int pass_count, fail_count;

  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_collected_export = new("item_collected_export", this);
    foreach (ref_mem[i]) ref_mem[i] = 8'h00;   // same as the DUT after reset
  endfunction

  // called automatically every time the monitor writes an item
  virtual function void write(mem_seq_item pkt);
    if (pkt.wr_en) begin
      ref_mem[pkt.addr] = pkt.wdata;
    end else if (pkt.rd_en) begin
      if (pkt.rdata == ref_mem[pkt.addr]) begin
        pass_count++;
        `uvm_info("SCB", $sformatf("PASS addr=%0d data=%0h", pkt.addr, pkt.rdata), UVM_LOW)
      end else begin
        fail_count++;
        `uvm_error("SCB", $sformatf("FAIL addr=%0d expected=%0h got=%0h",
                                    pkt.addr, ref_mem[pkt.addr], pkt.rdata))
      end
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SCB", $sformatf("Reads checked: %0d passed, %0d failed", pass_count, fail_count), UVM_NONE)
  endfunction
endclass
