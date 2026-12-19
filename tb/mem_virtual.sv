// Part 3: virtual sequencer and virtual sequence.

// A virtual sequencer drives no pins. It only holds handles to the real sequencers.
class mem_virtual_sequencer extends uvm_sequencer;
  `uvm_component_utils(mem_virtual_sequencer)
  mem_sequencer mem_sqr;                                         // set by the env in connect_phase
  function new(string name, uvm_component parent); super.new(name, parent); endfunction
endclass

// A virtual sequence makes no items itself. It starts other sequences, in order, on real sequencers.
class mem_vseq extends uvm_sequence;
  `uvm_object_utils(mem_vseq)
  `uvm_declare_p_sequencer(mem_virtual_sequencer)
  function new(string name = "mem_vseq"); super.new(name); endfunction

  virtual task body();
    mem_all_addr_seq fill = mem_all_addr_seq::type_id::create("fill");
    mem_wr_seq       wr   = mem_wr_seq::type_id::create("wr");
    mem_rd_seq       rd   = mem_rd_seq::type_id::create("rd");
    uvm_event reset_done  = uvm_event_pool::get_global("reset_done");
    reset_done.wait_on();                                        // 1. wait for the driver's event
    fill.start(p_sequencer.mem_sqr, this);                       // 2. write and read every address
    fork                                                         // 3. random writes and reads together
      wr.start(p_sequencer.mem_sqr, this);
      rd.start(p_sequencer.mem_sqr, this);
    join
  endtask
endclass
