// Driver: items to pins
class mem_driver extends uvm_driver #(mem_seq_item);
  `uvm_component_utils(mem_driver)
  virtual mem_if vif;

  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual mem_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface must be set")
  endfunction

  virtual task run_phase(uvm_phase phase);
    vif.drv_cb.wr_en <= 0;
    vif.drv_cb.rd_en <= 0;
    @(negedge vif.reset);                 // wait until reset is released
    forever begin
      seq_item_port.get_next_item(req);   // 1. ask the sequencer for the next item
      `uvm_info("DRV", $sformatf("%s from sequence %s: addr=%0d wdata=%0h",
                req.wr_en ? "WRITE" : "READ ", req.get_parent_sequence().get_name(),
                req.addr, req.wdata), UVM_MEDIUM)
      drive(req);                         // 2. wiggle the pins
      seq_item_port.item_done();          // 3. tell the sequencer we are done
    end
  endtask

  virtual task drive(mem_seq_item req);
    @(vif.drv_cb);                        // clock edge 1: put the request on the bus
    vif.drv_cb.addr  <= req.addr;
    vif.drv_cb.wr_en <= req.wr_en;
    vif.drv_cb.rd_en <= req.rd_en;
    vif.drv_cb.wdata <= req.wdata;
    @(vif.drv_cb);                        // clock edge 2: the DUT has acted, release the bus
    vif.drv_cb.wr_en <= 0;
    vif.drv_cb.rd_en <= 0;
    if (req.rd_en) begin
      @(vif.drv_cb);                      // clock edge 3: read data is now valid
      req.rdata = vif.drv_cb.rdata;
    end
  endtask
endclass
