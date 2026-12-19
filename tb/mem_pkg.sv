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
  `include "mem_coverage.sv"     // Part 3: functional coverage
  `include "mem_callbacks.sv"    // Part 3: callback hook, driver with hooks, reset event
  `include "mem_virtual.sv"      // Part 3: virtual sequencer + virtual sequence
  `include "mem_ral.sv"          // Part 3: register model, adapter, register sequence
  `include "mem_full_env.sv"     // Part 3: FIFO scoreboard + full environment
  `include "mem_tests.sv"        // the tests
endpackage
