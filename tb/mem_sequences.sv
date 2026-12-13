// Sequences: what stimulus to send
class mem_wr_seq extends uvm_sequence #(mem_seq_item);
  `uvm_object_utils(mem_wr_seq)
  function new(string name = "mem_wr_seq"); super.new(name); endfunction

  virtual task body();
    repeat (4) begin
      req = mem_seq_item::type_id::create("req");
      start_item(req);                                  // wait for the driver to be ready
      if (!req.randomize() with { wr_en == 1; })        // fill in random values
        `uvm_error("SEQ", "randomize failed")
      finish_item(req);                                 // hand it over, wait until driven
    end
  endtask
endclass

class mem_rd_seq extends uvm_sequence #(mem_seq_item);
  `uvm_object_utils(mem_rd_seq)
  function new(string name = "mem_rd_seq"); super.new(name); endfunction

  virtual task body();
    repeat (4) begin
      req = mem_seq_item::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { rd_en == 1; })
        `uvm_error("SEQ", "randomize failed")
      finish_item(req);
    end
  endtask
endclass

// A parent sequence that runs the other two in order
class mem_wr_rd_seq extends uvm_sequence #(mem_seq_item);
  `uvm_object_utils(mem_wr_rd_seq)
  function new(string name = "mem_wr_rd_seq"); super.new(name); endfunction

  virtual task body();
    mem_wr_seq wr = mem_wr_seq::type_id::create("wr");
    mem_rd_seq rd = mem_rd_seq::type_id::create("rd");
    wr.start(m_sequencer, this);
    rd.start(m_sequencer, this);
  endtask
endclass
