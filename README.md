# UVM for Beginners: complete code

The code from the **Nonatech** video series *UVM Tutorial for Beginners*, on YouTube at [@NonaTechHQ](https://www.youtube.com/@NonaTechHQ).

▶ **Watch Part 1:** [UVM Tutorial for Beginners: Factory, Sequences, Config DB (Part 1)](https://youtu.be/W5HoQHnAKJ0)

It is a complete SystemVerilog UVM testbench for one tiny design: a memory with **4 locations of 8 bits**. Every class shown in Part 1 is here, wired together so you can run it.

## Run it in your browser (free)

1. Open [EDA Playground](https://www.edaplayground.com) and log in (free account).
2. Copy [`eda_playground/design.sv`](eda_playground/design.sv) into the **design.sv** pane (right).
3. Copy [`eda_playground/testbench.sv`](eda_playground/testbench.sv) into the **testbench.sv** pane (left).
4. On the left, set **Testbench + Design** to *SystemVerilog/Verilog*, **UVM / OVM** to *UVM 1.2*, and pick a simulator such as *Synopsys VCS* or *Aldec Riviera-PRO*.
5. Click **Run**.

To run a different test, add it to **Run Options**, for example `+UVM_TESTNAME=mem_arb_test`.

## What you should see (`mem_wr_rd_test`)

- The testbench tree (`print_topology`): `uvm_test_top`, `env`, `agent`, `driver`, `sequencer`, `monitor`, `scb`.
- 8 `DRV` lines: 4 writes from sequence `wr`, then 4 reads from sequence `rd`.
- 4 `[SCB] PASS` lines, one per read, and at the end `Reads checked: 4 passed, 0 failed`.
- `UVM_ERROR : 0` and `UVM_FATAL : 0` in the report summary.

Addresses and data are random. To get different values, change the seed: for example `+ntb_random_seed=5` on VCS, or `-sv_seed 5` on Questa and Xcelium.

## Files

| File | What it is | Video chapter |
|---|---|---|
| `rtl/memory.sv` | The design under test: 4 × 8-bit memory | Our design: a tiny memory |
| `tb/mem_if.sv` | Interface + clocking blocks `drv_cb` and `mon_cb` | Interface and uvm_config_db |
| `tb/mem_seq_item.sv` | `mem_seq_item`: rand fields, constraint, field macros | UVM sequence item |
| `tb/mem_sequences.sv` | `mem_wr_seq`, `mem_rd_seq`, and the parent `mem_wr_rd_seq` | UVM sequence: start_item / finish_item |
| `tb/mem_sequencer.sv` | `mem_sequencer` | UVM sequencer and arbitration |
| `tb/mem_driver.sv` | Driver: gets the `vif` from `uvm_config_db`, turns items into pin activity | Interface and uvm_config_db (built fully in Part 2) |
| `tb/mem_err_driver.sv` | `err_driver`, a driver that injects errors | The UVM factory |
| `tb/mem_monitor.sv` | Monitor: pins back into items, through an analysis port | Part 2 |
| `tb/mem_agent.sv` | Agent: sequencer + driver + monitor, active or passive | The map / Part 2 |
| `tb/mem_scoreboard.sv` | Scoreboard with a reference model | The map / Part 2 |
| `tb/mem_env.sv` | Environment: agent + scoreboard | The map / Part 2 |
| `tb/mem_tests.sv` | The tests (below) | Phases and objections |
| `tb/mem_pkg.sv` | Package that `include`s the classes in order | |
| `tb/tb_top.sv` | Top module: clock, reset, DUT, `config_db::set`, `run_test()` | Interface and uvm_config_db |
| `eda_playground/` | The same code as two files, ready to paste | |

`eda_playground/` is generated from `rtl/` and `tb/` by `python3 scripts/make_eda_playground.py`. Edit the files in `rtl/` and `tb/`, then run the script again.

## Tests

| Test | What it shows |
|---|---|
| `mem_wr_rd_test` (default) | 4 random writes, then 4 random reads, each read checked by the scoreboard. Objections raised and dropped in `run_phase`. |
| `mem_demo_test` | `print`, `copy`, `clone` and `compare` on sequence items. |
| `mem_err_test` | Factory override: one line in the test swaps every `mem_driver` for `err_driver`, and the agent's code doesn't change. Look for `err_driver` in the topology and the `ERR_DRV` lines. |
| `mem_arb_test` | Arbitration: sequences A (priority 100), B (300) and C (200) ask for the driver at once. Under `UVM_SEQ_ARB_STRICT_FIFO`, B goes first, then C, then A. |

## Challenges from the video

1. Change `repeat (4)` to `repeat (10)` in both `mem_wr_seq` and `mem_rd_seq`. Run it and count the PASS lines.
2. Comment out `phase.raise_objection(this);` in `mem_wr_rd_test`. The test ends at time 0, with no error.
3. In `tb_top.sv`, change `"vif"` to `"mem_vif"`. The driver stops with `UVM_FATAL [NOVIF]`.
4. In `mem_arb_test`, try `UVM_SEQ_ARB_FIFO`, `UVM_SEQ_ARB_WEIGHTED`, `UVM_SEQ_ARB_RANDOM` and `UVM_SEQ_ARB_STRICT_RANDOM`, and compare the order of the `DRV` lines.

## Run it on your own simulator

From the repo root (flags can differ between tool versions):

```sh
# Siemens Questa
qrun -uvmhome uvm-1.2 +incdir+tb rtl/memory.sv tb/mem_if.sv tb/mem_pkg.sv tb/tb_top.sv +UVM_TESTNAME=mem_wr_rd_test

# Synopsys VCS
vcs -full64 -sverilog -ntb_opts uvm-1.2 +incdir+tb rtl/memory.sv tb/mem_if.sv tb/mem_pkg.sv tb/tb_top.sv
./simv +UVM_TESTNAME=mem_wr_rd_test

# Cadence Xcelium
xrun -uvm -uvmhome CDNS-1.2 +incdir+tb rtl/memory.sv tb/mem_if.sv tb/mem_pkg.sv tb/tb_top.sv +UVM_TESTNAME=mem_wr_rd_test
```

The code uses only standard UVM, so it works with UVM 1.2 and with IEEE 1800.2 (2017 and 2020) libraries.

## License

MIT. Use it, change it, share it.
