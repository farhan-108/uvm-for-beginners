// Part 3: functional coverage. A subscriber listens to the monitor and records what really happened.
class mem_coverage extends uvm_subscriber #(mem_seq_item);
  `uvm_component_utils(mem_coverage)
  mem_seq_item item;

  covergroup mem_cg;
    addr_cp : coverpoint item.addr;                              // 4 bins: addresses 0, 1, 2, 3
    op_cp   : coverpoint item.wr_en { bins read  = {0};          // 2 bins: read and write
                                      bins write = {1}; }
    addr_x_op : cross addr_cp, op_cp;                            // 8 bins: every address written AND read
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    mem_cg = new();                                              // a covergroup must be constructed
  endfunction

  // called by the monitor's analysis port, once per transaction
  virtual function void write(mem_seq_item t);
    item = t;
    mem_cg.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("COV", $sformatf("Functional coverage = %0.1f%%", mem_cg.get_coverage()), UVM_NONE)
  endfunction
endclass
