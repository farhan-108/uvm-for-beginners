// Part 3: the register layer (RAL). Our 4 memory locations, modelled as 4 registers.

class mem_reg extends uvm_reg;
  `uvm_object_utils(mem_reg)
  rand uvm_reg_field data;
  function new(string name = "mem_reg"); super.new(name, 8, UVM_NO_COVERAGE); endfunction

  virtual function void build();
    data = uvm_reg_field::type_id::create("data");
    // parent, size, lsb, access, volatile, reset value, has reset, is rand, individually accessible
    data.configure(this, 8, 0, "RW", 0, 8'h00, 1, 1, 0);
  endfunction
endclass

class mem_reg_block extends uvm_reg_block;
  `uvm_object_utils(mem_reg_block)
  rand mem_reg loc[4];
  function new(string name = "mem_reg_block"); super.new(name, UVM_NO_COVERAGE); endfunction

  virtual function void build();
    default_map = create_map("map", 0, 1, UVM_LITTLE_ENDIAN);   // base 0, 1 byte per address
    foreach (loc[i]) begin
      loc[i] = mem_reg::type_id::create($sformatf("loc%0d", i));
      loc[i].configure(this);
      loc[i].build();
      default_map.add_reg(loc[i], i, "RW");                      // loc0 at address 0 ... loc3 at 3
    end
    lock_model();
  endfunction
endclass

// The adapter translates between a register operation and our bus item.
class mem_reg_adapter extends uvm_reg_adapter;
  `uvm_object_utils(mem_reg_adapter)
  function new(string name = "mem_reg_adapter"); super.new(name); endfunction

  virtual function uvm_sequence_item reg2bus(const ref uvm_reg_bus_op rw);
    mem_seq_item item = mem_seq_item::type_id::create("item");
    item.addr  = rw.addr;
    item.wr_en = (rw.kind == UVM_WRITE);
    item.rd_en = (rw.kind == UVM_READ);
    item.wdata = rw.data;
    return item;
  endfunction

  virtual function void bus2reg(uvm_sequence_item bus_item, ref uvm_reg_bus_op rw);
    mem_seq_item item;
    if (!$cast(item, bus_item))
      `uvm_fatal("ADAPT", "bus_item is not a mem_seq_item")
    rw.kind   = item.wr_en ? UVM_WRITE : UVM_READ;
    rw.addr   = item.addr;
    rw.data   = item.wr_en ? item.wdata : item.rdata;
    rw.status = UVM_IS_OK;
  endfunction
endclass

// A register sequence: write and check by name, not by address.
class mem_ral_seq extends uvm_sequence #(mem_seq_item);
  `uvm_object_utils(mem_ral_seq)
  mem_reg_block regmodel;
  function new(string name = "mem_ral_seq"); super.new(name); endfunction

  virtual task body();
    uvm_status_e   status;
    uvm_reg_data_t value;
    regmodel.loc[3].write(status, 8'h17);                        // 1. write by name
    regmodel.loc[3].mirror(status, UVM_CHECK);                   // 2. read it and compare with the model
    regmodel.loc[3].read(status, value);                         // 3. read the value into a variable
    `uvm_info("RAL", $sformatf("loc3 = %0h", value), UVM_LOW)
  endtask
endclass
