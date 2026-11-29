# G13 -- T13: Forwarding Unit and Write-Back Mux

**Members:** Tanisha Mishra (250102100) · Ankit Chaurasiya (250102013) · Kunal Patil (250102055) · Pratibha (250102074)  
**Module owner for integration questions:** [Name]

> Replace the member and module-owner placeholders before submission. This README records the work and test evidence available in the current Group 13 repository. Do not mark T13-4 as passed until the integrated-core and trace-comparison results are available.

## 1. Files

| File | Description |
|---|---|
| `include/rv16_defs.vh` | Shared RV16 definitions, including forwarding and write-back select encodings. |
| `rtl/forward_unit.v` | Combinational forwarding selector for EX operands A and B. |
| `rtl/wb_mux.v` | Combinational write-back data selector in the MEM stage. |
| `tb/tb_forward_unit.v` | Self-checking testbench for T13-1 and T13-2; includes the Task 13 forwarding timing-diagram cases. |
| `tb/tb_wb_mux.v` | Self-checking testbench for T13-3. |
| `sw/tests/hazard_alu1.s` | Distance-1 dependency: MEM-to-EX forwarding on rs1, rs2 and both. |
| `sw/tests/hazard_alu2.s` | Distance-2 WB-to-EX and distance-3 register-file dependencies. |
| `sw/tests/hazard_double.s` | Two consecutive writes to the same destination; MEM must take priority over WB. |
| `sw/tests/hazard_x0.s` | Writes to x0 followed by uses of x0; x0 must never be forwarded. |
| `sw/tests/hazard_load.s` | Load-use dependencies on rs1 and rs2, plus an independent instruction after a load. |
| `sw/tests/hazard_store.s` | Store data/address dependencies from a preceding instruction or load. |
| `sw/tests/hazard_branch.s` | Branch operands produced by a preceding ALU instruction or load. |
| `sw/tests/hazard_jump.s` | Immediate use of JAL/JALR link values and JALR base dependency. |
| `sw/tests/hazard_csr.s` | Immediate use of a CSR read result; exercises the CSR-use bubble. |
| `sw/tests/hazard_md.s` | MUL/DIV operand and result dependencies, including back-to-back MUL instructions. |
| `sw/tests/hazard_freeze.s` | Data-RAM load wait states while an M instruction is in EX. |
| `sw/tests/hazard_mix.s` | 200-instruction pseudo-random hazard mix. |
| `scripts/gen_hazard_mix.py` | Deterministic Python generator for `sw/tests/hazard_mix.s`. |
| `scripts/vivado_ooc_G13.tcl` | Vivado out-of-context synthesis and timing report generator for Basys 3. |
| `doc/evidence/vivado/` | Vivado utilization, timing summary, worst-path and DRC reports, plus post-synthesis checkpoints. |
| `doc/evidence/synth_forward_unit.log` | Yosys synthesis log for the forwarding unit. |
| `doc/evidence/synth_wb_mux.log` | Yosys synthesis log for the write-back mux. |
| `Makefile` | Build targets for unit tests, lint, synthesis, waveform viewing and cleanup. |
| `doc/forward_unit_wave.png` | GTKWave screenshot for the forwarding-unit testbench. |
| `doc/wb_mux_wave.png` | GTKWave screenshot for the write-back mux testbench. |

## 2. Ports

### 2.1 `forward_unit`

| Port | Direction | Width | Description |
|---|---|---:|---|
| `ex_rs1` | Input | 4 | Source register 1 of the instruction in EX. |
| `ex_rs2` | Input | 4 | Source register 2 of the instruction in EX. |
| `mem_rd` | Input | 4 | Destination register in MEM. |
| `mem_rf_wen` | Input | 1 | MEM-stage register-file write enable. |
| `wb_rd` | Input | 4 | Destination register in WB. |
| `wb_rf_wen` | Input | 1 | WB-stage register-file write enable. |
| `fwd_a` | Output | 2 | Operand-A forwarding selection: `FWD_RF`, `FWD_WB` or `FWD_MEM`. |
| `fwd_b` | Output | 2 | Operand-B forwarding selection: `FWD_RF`, `FWD_WB` or `FWD_MEM`. |

### 2.2 `wb_mux`

| Port | Direction | Width | Description |
|---|---|---:|---|
| `wb_sel` | Input | 2 | Write-back source selection from `mem_ctrl[C_WB_SEL]`. |
| `mem_result` | Input | 16 | EX result carried in EX/MEM. |
| `load_data` | Input | 16 | Load data from the LSU. |
| `csr_rdata` | Input | 16 | CSR read data. |
| `wdata` | Output | 16 | Selected data sent to MEM/WB as `mem_wdata`. |

## 3. Design

```mermaid
flowchart LR
    subgraph EX["EX Stage"]
        FU["Forwarding Unit"]
        A["Operand A Mux"]
        B["Operand B Mux"]
        RS1["ID/EX rs1_data"] --> A
        RS2["ID/EX rs2_data"] --> B
        MEM["MEM result"] --> A
        MEM --> B
        WB["WB write-back data"] --> A
        WB --> B
        FU -->|fwd_a| A
        FU -->|fwd_b| B
        A --> OA["EX Operand A"]
        B --> OB["EX Operand B"]
    end

    subgraph MEMSTAGE["MEM Stage"]
        WM["Write-Back Mux"]
        LD["Load Data"] --> WM
        CSR["CSR Read Data"] --> WM
        MR["EX Result"] --> WM
        SEL["wb_sel"] --> WM
        WM --> WD["wdata → MEM/WB"]
    end
```

### 3.1 Forwarding unit

The forwarding unit is combinational. It independently selects the source for each EX operand.

Priority for each source register is:

1. **MEM forwarding:** if `mem_rf_wen` is asserted, `mem_rd` is nonzero, and `mem_rd` matches the EX source register, select `FWD_MEM`.
2. **WB forwarding:** otherwise, if `wb_rf_wen` is asserted, `wb_rd` is nonzero, and `wb_rd` matches the EX source register, select `FWD_WB`.
3. **Register file:** otherwise select `FWD_RF`.

MEM has priority over WB because it contains the newer result when both stages target the same register. Register x0 is excluded from forwarding.

The implementation uses the stage write-enable signals (`mem_rf_wen` and `wb_rf_wen`), not pipeline `valid` signals. This follows the Task 13 requirement for bus-freeze operation, where MEM/WB payloads may be held while a valid signal is zero.

### 3.2 Write-back mux

The write-back mux is combinational and selects the 16-bit value according to `wb_sel`:

| `wb_sel` | Selected value |
|---|---|
| `WB_EX` (`2'b00`) | `mem_result` |
| `WB_MEM` (`2'b01`) | `load_data` |
| `WB_CSR` (`2'b10`) | `csr_rdata` |
| Reserved (`2'b11`) | `16'd0` |

## 4. Verification

The following results were observed in the reorganized repository's local WSL run:

| Test ID / Command | What it checks | Result |
|---|---|---|
| `make lint` | Verilator lint of `forward_unit.v` and `wb_mux.v`. | **PASS** |
| T13-1 | Exhaustive forwarding check over `16^4 × 4 = 262,144` input combinations against a separate reference function in the testbench. | **PASS** |
| T13-2 | MEM-over-WB priority, x0 exclusion, write-enable cases and the Task 13 timing-diagram cases. | **PASS** |
| T13-3 | All four write-back select values; the testbench reports 4,004 cases. | **PASS** |
| `make test` | Compiles and runs both self-checking RTL testbenches. | **PASS** |
| T13-4 | All twelve hazard programs on G23's ISS and on the integrated core, with a clean trace comparison. | **PENDING — not completed in this submission snapshot** |

### Waveforms


**Forwarding Unit — T13-1 and T13-2**

![Forward Unit Waveform](forward_unit_wave.png)

**Write-Back Mux — T13-3**

![Write Back Mux Waveform](wb_mux_wave.png)

The forwarding-unit testbench includes the four-cycle Task 13 timing-diagram sequence (I2–I5) and directed priority/x0 cases. The exhaustive T13-1 loop is excluded from the VCD to keep the waveform compact; its result is reported separately by the testbench.



## 5. Synthesis

Synthesis was performed using AMD Xilinx Vivado 2025.2
for the Digilent Basys 3 FPGA.

**Target device:** xc7a35tcpg236-1 (Artix-7)

**Synthesis mode:** Out-of-context

**Timing constraint:** 20 ns virtual clock (50 MHz),
with zero input and output delays.

### 5.1 Resource Utilization

| Module | LUT | FF | LUTRAM | BRAM | DSP |
|---|---:|---:|---:|---:|---:|
| forward_unit | 12 | 0 | 0 | 0 | 0 |
| wb_mux | 16 | 0 | 0 | 0 | 0 |

### 5.2 Timing Analysis

| Module | Worst Path (ns) | WNS (ns) | TNS (ns) | Path Description |
|---|---:|---:|---:|---|
| forward_unit | 3.305 | 16.670 | 0.000 | wb_rd[1] to fwd_a[0], 2 LUT levels |
| wb_mux | 2.070 | 17.905 | 0.000 | mem_result[0] to wdata[0], 1 LUT level |

Both modules have zero failing setup endpoints under
the specified virtual-clock constraints.

### 5.3 Additional Observations

- No flip-flops, block RAMs, LUTRAMs or DSPs were inferred.
- Forwarding unit uses 12 Slice LUTs.
- Write-back mux uses 16 Slice LUTs.
- No latches were inferred in either module.

### 5.4 Limitations

These are post-synthesis out-of-context timing estimates
using a virtual 50 MHz clock and zero I/O delays.
They do not represent routed timing closure or full-core
timing verification.

Complete Vivado reports are available in:

`doc/evidence/vivado/`

The directory contains utilization, timing summary,
worst-path, DRC reports and post-synthesis checkpoints.



## 6. Task-specific items

### 6.1 Hazard regression programs

The twelve required program names and intended scenarios are listed in Section 1. The assembly programs are intended to be assembled and run first on G23's ISS, then on the integrated core as specified by Task 13.

### 6.2 Randomized mix generator

`scripts/gen_hazard_mix.py` generates `sw/tests/hazard_mix.s`.

- Generated randomized instruction lines: **200**
- Fixed seed: **`0x130013`**
- Self-checks generated: **14** (10 register checks and 4 memory checks)
- Success mailbox value: **`0x600D`**
- Failure mailbox values: **`0xBAD0 + n`** for check number `n`

Regenerate the program from the repository root with:

```bash
python3 scripts/gen_hazard_mix.py
```

The generated file is deterministic for the fixed seed. Regeneration overwrites `sw/tests/hazard_mix.s`, so commit the generated result together with the generator.

### 6.3 Integration status

T13-4 requires all twelve programs to pass on G23's ISS and on the integrated core, followed by a clean trace comparison. The integrated-core run and its `pipe.log`/trace evidence were not available for this submission snapshot. Consequently, T13-4 is marked **PENDING**, not PASS.

## 7. Known issues


1. Full T13-4 integration and clean trace comparison remain pending.
2. Cycle-by-cycle hazard timing has not been documented because the integrated-core `pipe.log` is not yet available.
3. Vivado timing results are post-synthesis out-of-context estimates and do not represent routed timing closure or full-core timing verification.
4. The module owner for integration questions must be identified before submission.

