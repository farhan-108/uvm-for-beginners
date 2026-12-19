// Tests
class mem_base_test extends uvm_test;
  `uvm_component_utils(mem_base_test)
  mem_env env;

  function new(string name = "mem_base_test", uvm_component parent = null); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = mem_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    uvm_root::get().print_topology();     // print the testbench tree
  endfunction
endclass

class mem_wr_rd_test extends mem_base_test;
  `uvm_component_utils(mem_wr_rd_test)
  function new(string name = "mem_wr_rd_test", uvm_component parent = null); super.new(name, parent); endfunction

  virtual task run_phase(uvm_phase phase);
    mem_wr_rd_seq seq = mem_wr_rd_seq::type_id::create("seq");
    phase.raise_objection(this);           // "don't end the test yet"
    seq.start(env.agent.sequencer);
    #20;                                   // let the last read finish
    phase.drop_objection(this);            // "I'm done"
  endtask
endclass

// ---------------------------------------------------------------------------
// Extra tests that match other parts of the video
// ---------------------------------------------------------------------------

// Chapter "UVM sequence item": print, copy, clone and compare (no pins involved)
class mem_demo_test extends mem_base_test;
  `uvm_component_utils(mem_demo_test)
  function new(string name = "mem_demo_test", uvm_component parent = null); super.new(name, parent); endfunction

  virtual task run_phase(uvm_phase phase);
    mem_seq_item item1, item2, item3;
    phase.raise_objection(this);
    item1 = mem_seq_item::type_id::create("item1");
    item2 = mem_seq_item::type_id::create("item2");

    void'(item1.randomize());
    item1.print();
    item2.copy(item1);                   // copy: item2 must already exist
    $cast(item3, item1.clone());         // clone: creates item3 for us
    if (item1.compare(item2))
      `uvm_info("DEMO", "item1 and item2 match", UVM_LOW)
    if (item3.compare(item1))
      `uvm_info("DEMO", "item3 (the clone) matches item1 too", UVM_LOW)
    phase.drop_objection(this);
  endtask
endclass

// Chapter "UVM factory": one line in a test swaps every mem_driver for err_driver.
// The agent's code does not change. Look for "err_driver" in the printed topology and
// for the ERR_DRV lines in the log. (The scoreboard still passes here: it models what it
// sees on the pins, and the pins really do carry the corrupted data.)
class mem_err_test extends mem_wr_rd_test;
  `uvm_component_utils(mem_err_test)
  function new(string name = "mem_err_test", uvm_component parent = null); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    mem_driver::type_id::set_type_override(err_driver::get_type());   // before the env is built
    super.build_phase(phase);
  endfunction
endclass

// Chapter "UVM sequencer and arbitration": three sequences ask for the driver at the same time.
// A = priority 100, B = 300, C = 200. Under STRICT_FIFO the highest priority goes first: B, C, A.
// Try the other modes: UVM_SEQ_ARB_FIFO (the default), _WEIGHTED, _RANDOM, _STRICT_RANDOM.
class mem_arb_test extends mem_base_test;
  `uvm_component_utils(mem_arb_test)
  function new(string name = "mem_arb_test", uvm_component parent = null); super.new(name, parent); endfunction

  virtual task run_phase(uvm_phase phase);
    mem_wr_seq a = mem_wr_seq::type_id::create("A");
    mem_wr_seq b = mem_wr_seq::type_id::create("B");
    mem_wr_seq c = mem_wr_seq::type_id::create("C");
    phase.raise_objection(this);
    env.agent.sequencer.set_arbitration(UVM_SEQ_ARB_STRICT_FIFO);
    fork                                              // priority is the third argument
      a.start(env.agent.sequencer, null, 100);
      b.start(env.agent.sequencer, null, 300);
      c.start(env.agent.sequencer, null, 200);
    join
    #20;
    phase.drop_objection(this);
  endtask
endclass

// ---------------------------------------------------------------------------
// Part 2 tests
// ---------------------------------------------------------------------------

// Chapter "Full run": write all four addresses, then read them back.
// With the planted bug (+define+PLANT_BUG), the read of address 3 FAILs in the scoreboard.
class mem_all_addr_test extends mem_base_test;
  `uvm_component_utils(mem_all_addr_test)
  function new(string name = "mem_all_addr_test", uvm_component parent = null); super.new(name, parent); endfunction

  virtual task run_phase(uvm_phase phase);
    mem_all_addr_seq seq = mem_all_addr_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agent.sequencer);
    #20;
    phase.drop_objection(this);
  endtask
endclass

// Chapter "UVM agent: active vs passive": one config_db line makes the agent passive.
// The printed topology then shows the agent with only its monitor: no driver, no sequencer.
// (Nothing drives the pins in this test, so it ends at time 0. It is here to show the structure.)
class mem_passive_test extends mem_base_test;
  `uvm_component_utils(mem_passive_test)
  function new(string name = "mem_passive_test", uvm_component parent = null); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    uvm_config_db#(uvm_active_passive_enum)::set(this, "env.agent", "is_active", UVM_PASSIVE);
    super.build_phase(phase);
  endfunction
endclass

// ---------------------------------------------------------------------------
// Part 3 tests: they use mem_full_env, and swap in the driver with hooks
// ---------------------------------------------------------------------------
class mem_p3_base_test extends uvm_test;
  `uvm_component_utils(mem_p3_base_test)
  mem_full_env env;

  function new(string name = "mem_p3_base_test", uvm_component parent = null); super.new(name, parent); endfunction

  function void build_phase(uvm_phase phase);
    mem_driver::type_id::set_type_override(mem_hook_driver::get_type());   // the driver with hooks
    super.build_phase(phase);
    env = mem_full_env::type_id::create("env", this);
  endfunction
endclass

// Chapter "Functional coverage": the random Part 2 sequence passes, but coverage shows what it missed.
class mem_cov_test extends mem_p3_base_test;
  `uvm_component_utils(mem_cov_test)
  function new(string name = "mem_cov_test", uvm_component parent = null); super.new(name, parent); endfunction

  virtual task run_phase(uvm_phase phase);
    mem_wr_rd_seq seq = mem_wr_rd_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agent.sequencer);
    #20;
    phase.drop_objection(this);
  endtask
endclass

// Chapter "Virtual sequences": one virtual sequence runs the whole plan. Coverage reaches 100%.
class mem_vseq_test extends mem_p3_base_test;
  `uvm_component_utils(mem_vseq_test)
  function new(string name = "mem_vseq_test", uvm_component parent = null); super.new(name, parent); endfunction

  virtual task run_phase(uvm_phase phase);
    mem_vseq vseq = mem_vseq::type_id::create("vseq");
    phase.raise_objection(this);
    vseq.start(env.vsqr);
    #20;
    phase.drop_objection(this);
  endtask
endclass

// Chapter "Callbacks": the same plan, with idle clocks plugged in before every item. No driver code changes.
class mem_cb_test extends mem_vseq_test;
  `uvm_component_utils(mem_cb_test)
  function new(string name = "mem_cb_test", uvm_component parent = null); super.new(name, parent); endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    mem_delay_cb cb = mem_delay_cb::type_id::create("cb");
    uvm_callbacks#(mem_hook_driver, mem_drv_cb)::add(null, cb);  // null = every mem_hook_driver
  endfunction
endclass

// Chapter "RAL": write and check loc3 by name. With +define+PLANT_BUG, mirror() reports the mismatch.
class mem_ral_test extends mem_p3_base_test;
  `uvm_component_utils(mem_ral_test)
  function new(string name = "mem_ral_test", uvm_component parent = null); super.new(name, parent); endfunction

  virtual task run_phase(uvm_phase phase);
    mem_ral_seq seq = mem_ral_seq::type_id::create("seq");
    seq.regmodel = env.regmodel;
    phase.raise_objection(this);
    uvm_event_pool::get_global("reset_done").wait_on();
    seq.start(env.agent.sequencer);
    #20;
    phase.drop_objection(this);
  endtask
endclass
