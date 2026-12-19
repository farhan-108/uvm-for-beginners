// Part 3: callbacks and events.
typedef class mem_hook_driver;

// The callback base class: one empty hook. It does nothing until a test plugs in a child class.
class mem_drv_cb extends uvm_callback;
  `uvm_object_utils(mem_drv_cb)
  function new(string name = "mem_drv_cb"); super.new(name); endfunction
  virtual task pre_drive(mem_hook_driver drv, mem_seq_item req); endtask
endclass

// The Part 2 driver with two additions: an event when reset ends, and a callback hook before each item.
class mem_hook_driver extends mem_driver;
  `uvm_component_utils(mem_hook_driver)
  `uvm_register_cb(mem_hook_driver, mem_drv_cb)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual task run_phase(uvm_phase phase);
    uvm_event reset_done = uvm_event_pool::get_global("reset_done");
    vif.drv_cb.wr_en <= 0;
    vif.drv_cb.rd_en <= 0;
    @(negedge vif.reset);
    reset_done.trigger();                                        // event: tell anyone waiting that reset is over
    forever begin
      seq_item_port.get_next_item(req);
      `uvm_do_callbacks(mem_hook_driver, mem_drv_cb, pre_drive(this, req))   // hook: plugged-in code runs here
      drive(req);
      seq_item_port.item_done();
    end
  endtask
endclass

// A callback a test can plug in: wait 1 to 3 idle clocks before each item.
class mem_delay_cb extends mem_drv_cb;
  `uvm_object_utils(mem_delay_cb)
  function new(string name = "mem_delay_cb"); super.new(name); endfunction

  virtual task pre_drive(mem_hook_driver drv, mem_seq_item req);
    int n = $urandom_range(1, 3);
    repeat (n) @(drv.vif.drv_cb);
    `uvm_info("CB", $sformatf("waited %0d idle clocks", n), UVM_MEDIUM)
  endtask
endclass
