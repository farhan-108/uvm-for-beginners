// Part 3: a scoreboard that buffers items in a TLM FIFO and checks them in run_phase.
class mem_fifo_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(mem_fifo_scoreboard)
  uvm_tlm_analysis_fifo #(mem_seq_item) fifo;                    // stores every item the monitor writes
  bit [7:0] ref_mem [4];
  int pass_count, fail_count;

  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fifo = new("fifo", this);
    foreach (ref_mem[i]) ref_mem[i] = 8'h00;
  endfunction

  virtual task run_phase(uvm_phase phase);
    mem_seq_item pkt;
    forever begin
      fifo.get(pkt);                                             // blocks until the FIFO has an item
      if (pkt.wr_en) ref_mem[pkt.addr] = pkt.wdata;
      else if (pkt.rdata == ref_mem[pkt.addr]) pass_count++;
      else begin
        fail_count++;
        `uvm_error("SCB", $sformatf("FAIL addr=%0d expected=%0h got=%0h",
                                    pkt.addr, ref_mem[pkt.addr], pkt.rdata))
      end
    end
  endtask

  function void report_phase(uvm_phase phase);
    `uvm_info("SCB", $sformatf("Reads checked: %0d passed, %0d failed", pass_count, fail_count), UVM_NONE)
  endfunction
endclass

// Part 3 environment: the Part 2 agent, plus coverage, a virtual sequencer and the register model.
class mem_full_env extends uvm_env;
  `uvm_component_utils(mem_full_env)
  mem_agent                       agent;
  mem_fifo_scoreboard             scb;
  mem_coverage                    cov;
  mem_virtual_sequencer           vsqr;
  mem_reg_block                   regmodel;
  mem_reg_adapter                 adapter;
  uvm_reg_predictor #(mem_seq_item) predictor;

  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent     = mem_agent::type_id::create("agent", this);
    scb       = mem_fifo_scoreboard::type_id::create("scb", this);
    cov       = mem_coverage::type_id::create("cov", this);
    vsqr      = mem_virtual_sequencer::type_id::create("vsqr", this);
    predictor = uvm_reg_predictor#(mem_seq_item)::type_id::create("predictor", this);
    adapter   = mem_reg_adapter::type_id::create("adapter");
    regmodel  = mem_reg_block::type_id::create("regmodel");
    regmodel.build();
  endfunction

  function void connect_phase(uvm_phase phase);
    // one analysis port, three listeners
    agent.monitor.item_collected_port.connect(scb.fifo.analysis_export);
    agent.monitor.item_collected_port.connect(cov.analysis_export);
    agent.monitor.item_collected_port.connect(predictor.bus_in);
    vsqr.mem_sqr = agent.sequencer;
    regmodel.default_map.set_sequencer(agent.sequencer, adapter);
    regmodel.default_map.set_auto_predict(0);                    // the predictor updates the model instead
    predictor.map     = regmodel.default_map;
    predictor.adapter = adapter;
  endfunction
endclass
