# UVM for Beginners: complete code

The code from the **Nonatech** video series *UVM Tutorial for Beginners*, on YouTube at [@NonaTechHQ](https://www.youtube.com/@NonaTechHQ).

▶ **Watch Part 1:** [UVM Tutorial for Beginners: Factory, Sequences, Config DB (Part 1)](https://youtu.be/W5HoQHnAKJ0)

▶ **Watch Part 2:** [Build a complete UVM testbench: driver, monitor, agent, scoreboard](https://youtu.be/WExnWbzn9CM)

▶ **Watch Part 3:** [Coverage, virtual sequences, callbacks, events, TLM and RAL](https://youtu.be/drqG356mYrQ)

It is a complete SystemVerilog UVM testbench for one tiny design: a memory with **4 locations of 8 bits**. Every class shown in Part 1, Part 2 and Part 3 is here, wired together so you can run it.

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
| `tb/mem_sequences.sv` | `mem_wr_seq`, `mem_rd_seq`, the parent `mem_wr_rd_seq`, and `mem_all_addr_seq` (Part 2) | UVM sequence: start_item / finish_item |
| `tb/mem_sequencer.sv` | `mem_sequencer` | UVM sequencer and arbitration |
| `tb/mem_driver.sv` | Driver: gets the `vif` from `uvm_config_db`, turns items into pin activity | Part 2: UVM driver: clock by clock; Driver and sequencer handshake |
| `tb/mem_err_driver.sv` | `err_driver`, a driver that injects errors | The UVM factory |
| `tb/mem_monitor.sv` | Monitor: pins back into items, through an analysis port | Part 2: UVM monitor and analysis port |
| `tb/mem_agent.sv` | Agent: sequencer + driver + monitor, active or passive | Part 2: UVM agent: active vs passive |
| `tb/mem_scoreboard.sv` | Scoreboard with a reference model | Part 2: UVM scoreboard with a reference model |
| `tb/mem_env.sv` | Environment: agent + scoreboard | Part 2: UVM environment (env) |
| `tb/mem_tests.sv` | The tests (below) | Phases and objections; Part 2: UVM test |
| `tb/mem_coverage.sv` | Part 3: coverage collector (`uvm_subscriber`) with a covergroup, 2 coverpoints and a cross | Part 3: UVM functional coverage |
| `tb/mem_virtual.sv` | Part 3: `mem_virtual_sequencer` and the virtual sequence `mem_vseq` | Part 3: Virtual sequence and virtual sequencer |
| `tb/mem_callbacks.sv` | Part 3: callback hook `mem_drv_cb`, the driver with hooks `mem_hook_driver` (it also triggers the `reset_done` event), and `mem_delay_cb` | Part 3: UVM callbacks; UVM events |
| `tb/mem_ral.sv` | Part 3: register model (4 registers `loc0`..`loc3`), adapter, and `mem_ral_seq` | Part 3: UVM RAL |
| `tb/mem_full_env.sv` | Part 3: scoreboard with a `uvm_tlm_analysis_fifo`, and `mem_full_env` (agent, scoreboard, coverage, virtual sequencer, register model, predictor) | Part 3: TLM ports and the analysis FIFO |
| `tb/mem_pkg.sv` | Package that `include`s the classes in order | |
| `tb/tb_top.sv` | Top module: clock, reset, DUT, `config_db::set`, `run_test()` | Interface and uvm_config_db; Part 2: tb_top and run_test() |
| `eda_playground/` | The same code as two files, ready to paste | |

`eda_playground/` is generated from `rtl/` and `tb/` by `python3 scripts/make_eda_playground.py`. Edit the files in `rtl/` and `tb/`, then run the script again.

## Tests

| Test | What it shows |
|---|---|
| `mem_wr_rd_test` (default) | 4 random writes, then 4 random reads, each read checked by the scoreboard. Objections raised and dropped in `run_phase`. |
| `mem_demo_test` | `print`, `copy`, `clone` and `compare` on sequence items. |
| `mem_err_test` | Factory override: one line in the test swaps every `mem_driver` for `err_driver`, and the agent's code doesn't change. Look for `err_driver` in the topology and the `ERR_DRV` lines. |
| `mem_arb_test` | Arbitration: sequences A (priority 100), B (300) and C (200) ask for the driver at once. Under `UVM_SEQ_ARB_STRICT_FIFO`, B goes first, then C, then A. |
| `mem_all_addr_test` (Part 2) | Writes addresses 0, 1, 2, 3 with non-zero data, then reads them back in order. Clean design: 4 PASS. With the planted bug: the read of address 3 FAILs. |
| `mem_cov_test` (Part 3) | The random Part 2 sequence on the Part 3 environment. Prints `Functional coverage = ...%` at the end. Some cross bins are usually empty. |
| `mem_vseq_test` (Part 3) | The virtual sequence: waits for the `reset_done` event, runs `mem_all_addr_seq`, then a write and a read sequence at the same time. Coverage reaches 100%. |
| `mem_cb_test` (Part 3) | Same as `mem_vseq_test`, with `mem_delay_cb` plugged in: look for `[CB] waited N idle clocks`. |
| `mem_ral_test` (Part 3) | Writes 17 to `loc3` by name, then `mirror(UVM_CHECK)` and `read()`. With the planted bug, `mirror` reports that the value read from the DUT does not match the mirrored value. |
| `mem_passive_test` (Part 2) | One `uvm_config_db` line makes the agent passive. The topology shows the agent with only its monitor. Nothing drives the pins, so it ends at time 0. |

## Part 2: plant a bug and watch the scoreboard catch it

`rtl/memory.sv` has a planted bug you can switch on: with `PLANT_BUG` defined, writes to address 3 are dropped (`if (wr_en && addr != 3)`).

- EDA Playground: add `+define+PLANT_BUG` to **Compile Options**, and `+UVM_TESTNAME=mem_all_addr_test` to **Run Options**.
- Your own simulator: add `+define+PLANT_BUG` to the compile command.

You should see 3 `PASS` lines, then `UVM_ERROR ... [SCB] FAIL addr=3 expected=.. got=0`, `Reads checked: 3 passed, 1 failed`, and `UVM_ERROR : 1` in the summary. With `mem_wr_rd_test` the random addresses may not catch it: a random test can miss a bug.

## Part 3: coverage, virtual sequences, callbacks, events, TLM and RAL

The Part 3 tests use `mem_full_env` and swap in `mem_hook_driver` with a factory override (in `mem_p3_base_test`). Try them with the planted bug on:

- `+define+PLANT_BUG +UVM_TESTNAME=mem_cov_test`: the scoreboard may report 0 failures, and the coverage line shows why the bug was missed.
- `+define+PLANT_BUG +UVM_TESTNAME=mem_vseq_test`: coverage reaches 100%, and the scoreboard FAILs at address 3.
- `+define+PLANT_BUG +UVM_TESTNAME=mem_ral_test`: the register model reports the mismatch on `regmodel.loc3`.

Coverage numbers need a simulator that supports covergroups (most commercial ones on EDA Playground do).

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

### Part 2 challenges

5. Run `mem_passive_test` and compare its topology with `mem_wr_rd_test`: the driver and sequencer are gone.
6. Comment out `seq_item_port.item_done();` in `mem_driver`. The sequence hangs in `finish_item`, and UVM reports an error on the next `get_next_item`.
7. Comment out the `connect` line in `mem_env`. Every test now "passes" with `Reads checked: 0 passed, 0 failed`.
8. Plant your own bug in `rtl/memory.sv` (for example, make a write to address 3 land in address 2) and see which reads fail.

### Part 3 challenges

9. In `mem_coverage`, add a coverpoint on `wdata` with bins `zero`, `low` (1 to 127) and `high` (128 to 255). Which bin does `mem_all_addr_seq` never hit?
10. In `mem_vseq`, change `reset_done.wait_on()` to `reset_done.wait_trigger()` and start the sequence later with `#50;` before it. The test hangs.
11. Write a callback that sets `req.wdata = 8'hFF` in `pre_drive`. Does the scoreboard catch it? Why not?
12. In `mem_ral_seq`, replace `loc[3]` with `loc[2]`, run with the planted bug, and check that the error goes away.
