// Everything class-based lives in one package. The order matters: a class must be
// compiled before a class that uses it.
package mem_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "mem_seq_item.sv"     // the data: one memory transaction
  `include "mem_sequences.sv"    // the stimulus: write, read, write-then-read
  `include "mem_sequencer.sv"    // routes items to the driver
  `include "mem_driver.sv"       // items -> pins
  `include "mem_err_driver.sv"   // a driver that injects errors (factory example)
  `include "mem_monitor.sv"      // pins -> items
  `include "mem_agent.sv"        // sequencer + driver + monitor
  `include "mem_scoreboard.sv"   // reference model + compare
  `include "mem_env.sv"          // agent + scoreboard
  `include "mem_tests.sv"        // the tests
endpackage
