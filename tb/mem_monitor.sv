// Monitor: pins back to items
class mem_monitor extends uvm_monitor;
  `uvm_component_utils(mem_monitor)
  virtual mem_if vif;
  uvm_analysis_port #(mem_seq_item) item_collected_port;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    item_collected_port = new("item_collected_port", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual mem_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface must be set")
  endfunction

  virtual task run_phase(uvm_phase phase);
    mem_seq_item item;
    forever begin
      @(vif.mon_cb);
      if (vif.mon_cb.wr_en || vif.mon_cb.rd_en) begin
        item = mem_seq_item::type_id::create("item");
        item.addr  = vif.mon_cb.addr;
        item.wr_en = vif.mon_cb.wr_en;
        item.rd_en = vif.mon_cb.rd_en;
        item.wdata = vif.mon_cb.wdata;
        if (item.rd_en) begin
          @(vif.mon_cb);                  // read data arrives one clock later
          item.rdata = vif.mon_cb.rdata;
        end
        item_collected_port.write(item);  // broadcast to everyone listening
      end
    end
  endtask
endclass
