// A driver that injects errors (the factory-override example from the video)
// It extends mem_driver, so the agent can build it without changing a line of the agent.
class err_driver extends mem_driver;
  `uvm_component_utils(err_driver)

  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  // Corrupt every write: flip the lowest data bit before it goes on the pins
  virtual task drive(mem_seq_item req);
    if (req.wr_en) begin
      `uvm_info("ERR_DRV", $sformatf("corrupting wdata %0h -> %0h", req.wdata, req.wdata ^ 8'h01), UVM_LOW)
      req.wdata ^= 8'h01;
    end
    super.drive(req);
  endtask
endclass
