# RV32I CPU in SystemVerilog

Two cores that run the RV32I base instruction set:

- a single-cycle core, where every instruction finishes in one clock
- a 5-stage pipelined core (fetch, decode, execute, memory, write back) with forwarding, a load-use stall and branch flushing

Both cores are built from the same blocks, and the same test programs run on both.

![Datapath of the five-stage pipeline](docs/pipeline.png)

The diagram is drawn from `rtl/top_pipeline.sv` and uses its block and signal names. A scalable copy is in [docs/pipeline.svg](docs/pipeline.svg).

## Results

Simulated in Icarus Verilog 14.

- All 11 unit testbenches pass (over 46,000 checks).
- All 20 test programs pass on both cores: 40 of 40 checks. Each check compares all 31 registers and the whole data memory with a Python reference model of the instruction set.

| Program | Instructions | Single-cycle | Pipeline | Pipeline CPI |
|---|---|---|---|---|
| bubble sort, 16 numbers | 1035 | 1035 cycles | 1547 cycles | 1.49 |
| gcd and multiply | 411 | 411 | 567 | 1.38 |
| first 20 Fibonacci numbers | 165 | 165 | 207 | 1.25 |
| 8 random programs | 140 to 158 each | | | 1.18 to 1.31 |

CPI is cycles per instruction. The pipeline needs more cycles than the single-cycle core, but each of its cycles only has to cover one stage instead of the whole instruction, which is what allows a faster clock. Clock speed needs synthesis, which this project doesn't cover yet.

### What the pipeline does, cycle by cycle

![Pipeline chart from simulation](docs/pipeline_trace.png)

This chart comes straight from the simulator. `tb/trace_tb.sv` runs `programs/12_pipeline_demo.s` and prints what is in every stage on every cycle ([docs/pipeline_trace.txt](docs/pipeline_trace.txt)), and `tools/plot_trace.py` draws it. It shows forwarding from both later stages, the one-cycle wait after a load, and the two instructions thrown away behind a taken branch.

## What is inside

```
rtl/        the hardware (filelist.f gives the compile order)
tb/         testbenches
programs/   test programs in RISC-V assembly
tools/      Python assembler, reference model, test generators and drawing scripts
playground/ ready-to-paste files for EDA Playground
docs/       diagram and pipeline chart
```

### Hardware (rtl/)

| File | What it does |
|---|---|
| riscv_pkg.sv | opcodes and control codes shared by every file |
| program_counter.sv | PC register, with an enable for stalls |
| inst_mem.sv | instruction memory, 1024 words |
| data_mem.sv | data memory with byte, half and word loads and stores |
| reg_file.sv | 32 registers, x0 is always 0, optional write-through for the pipeline |
| imm_gen.sv | immediates for the I, S, B, U and J formats |
| alu_logic.sv | add, sub, shifts, compares, logic ops |
| branch_comp.sv | equal and less-than, signed or unsigned |
| control_unit.sv | decodes an instruction into the datapath control signals |
| top_single_cycle.sv | the single-cycle core |
| pipe_reg.sv | pipeline register with stall and flush |
| fwd_logic.sv | forwarding from the MEM and WB stages into EX, and into a store's data in MEM |
| hazard_detection.sv | load-use stall and flushes on a taken branch or jump |
| top_pipeline.sv | the pipelined core |

### How the pipeline handles hazards

- A result is forwarded to the next instructions as soon as it is computed, so back-to-back dependent instructions don't wait.
- A load followed straight away by an instruction that uses the loaded value waits one cycle. A store of a just-loaded value doesn't wait: the value is forwarded into the memory stage.
- Branches are assumed not taken. If a branch is taken, or on a jump, the two instructions fetched behind it are thrown away, which costs 2 cycles.

## Testing

Every block has its own self-checking testbench, and `tb/unit_tb.sv` runs all 11 of them together.

The system testbench `tb/top_tb.sv` loads each program into both cores, runs it to the end, and checks the registers and data memory. The programs are:

| Program | Covers |
|---|---|
| 01_alu_rtype, 02_alu_itype | every arithmetic and logic instruction, with edge values |
| 03_upper | lui and auipc |
| 04_load_store | every load and store size at every offset |
| 05_branches, 06_jumps | every branch taken and not taken, jal, jalr, nested calls |
| 07_data_hazards | forwarding, load-use stalls, load then store, load then branch or jalr, writes to x0 |
| 08_control_hazards | instructions behind a taken branch or jump must leave no trace |
| 09_fibonacci, 10_bubble_sort, 11_gcd_multiply | small real programs |
| 12_pipeline_demo | the program in the chart above |
| r01 to r08_random | random programs full of back-to-back dependences |

## Running it

### With Icarus Verilog

`filelist.f` lists the RTL in compile order (package first).

```
iverilog -g2012 -I tb -c filelist.f -o sim.vvp tb/top_tb.sv
vvp sim.vvp
```

Unit tests:

```
iverilog -g2012 -c filelist.f -c tb/unit_files.f -s unit_tb -o unit.vvp
vvp unit.vvp
```

Pipeline trace for the chart:

```
iverilog -g2012 -c filelist.f -o trace.vvp tb/trace_tb.sv
vvp trace.vvp
```

### On EDA Playground (nothing to install)

1. Open edaplayground.com and log in.
2. Paste `playground/system/design.sv` into the design pane and `playground/system/testbench.sv` into the testbench pane.
3. Pick Icarus Verilog and make sure the compile options include `-g2012`.
4. Press Run. Each program prints PASS or FAIL for both cores with its cycle count.

For the unit tests, do the same with the files in `playground/unit/`.

### Changing or adding test programs

Needs Python 3, no extra packages.

```
python tools/gen_tests.py        # assemble programs/*.s and write tb/programs.svh
python tools/make_playground.py  # rebuild the playground files
```

`python tools/rvasm.py file.s` prints the machine code of one program.
