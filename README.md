# RV32I Multicycle Processor (Verilog)

A 32-bit educational processor implementing a **subset of RV32I** in a five-cycle datapath. Designed for behavioral simulation and a Spartan-7 target in Vivado. It is not an ISA-compliant production core.

## Architecture

```mermaid
flowchart LR
    PC[Program counter] --> IM[Instruction ROM]
    IM --> IR[Instruction register]
    IR --> RF[32 × 32 register file]
    IR --> CU[Control FSM]
    IR --> IMM[Immediate generator]
    RF --> AB[A and B registers]
    PC --> MUX[ALU input multiplexers]
    AB --> MUX
    IMM --> MUX
    MUX --> ALU[32-bit ALU]
    ALU --> AO[ALUout register]
    AO --> DM[Data RAM]
    AB --> DM
    DM --> MDR[Memory data register]
    AO --> WB[Writeback mux]
    MDR --> WB
    WB --> RF
    ALU --> PC
    CU -. control signals .-> MUX
    CU -. control signals .-> RF
    CU -. control signals .-> PC
```

The diagram is conceptual: branch and jump targets are calculated separately from the saved instruction address (`PC - 4`) and sign-extended immediate. The actual RTL provides the full mux and control interconnections.

| Cycle | State | Operation |
|---:|---|---|
| 1 | IF | Fetch instruction and advance PC |
| 2 | ID | Decode and latch source operands |
| 3 | EX | Execute ALU, compute address or branch comparison |
| 4 | MEM | Access data RAM or update branch/jump PC |
| 5 | WB | Write results into the register file |

## Implemented instruction subset

| Class | Instructions |
|---|---|
| Register arithmetic and logic | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU |
| Immediate arithmetic and logic | ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU |
| Memory | LW, SW (aligned words only) |
| Control flow | BEQ, BNE, JAL |

The core provides separate 1 KiB instruction ROM and data RAM. x0 is hardwired to zero. Reset initializes x1/x2/x3 to teaching values 5/10/3; RAM retains data across reset. Unaligned or out-of-range accesses return NOP/zero or ignore stores; no traps or illegal instruction detection are implemented. JALR, LUI, AUIPC and other RV32I instructions are not supported.

## Verification

With Icarus Verilog installed:

```sh
make test
```

Two self-checking testbenches are provided:

- `sim/riscv_top_tb.v`: original 14-check ROM, memory, BEQ/BNE, JAL and backward control-flow regression.
- `sim/rv32i_extended_tb.v`: 24 additional checks for signed/unsigned comparisons, shifts, immediate operations, x0 writes, aligned and invalid memory accesses, and PC progression.

Both regressions passed on 1 January 2027 in [GitHub Actions](https://github.com/vasistvikas/RV32I-Multicycle/actions/runs/53112973136). Passing the 38 directed checks is not equivalent to full RV32I compliance.

## Vivado

Vivado 2025.2 project generation targets `xc7s50csga324-1`.

```sh
vivado -mode batch -source create_project.tcl
```

Open `build/rv32i.xpr` and run behavioral simulation. The project script includes the original testbench by default; add the extended testbench as a simulation source and select its top to run it separately.

The 10 ns XDC clock target is not an achieved hardware frequency. The current top exposes only `alive = pc_write`, so synthesis may optimize away unobservable CPU logic. A meaningful debug/output interface and board constraints are required before claiming full FPGA implementation metrics or producing a useful bitstream. This repository does not contain resource, routed timing or power reports for the current RTL.

## Repository layout

```
rtl/             CPU modules: ALU, PC, IR, register file, control, datapath, memories
sim/             Original and extended behavioral regression testbenches
create_project.tcl  Vivado project creation
rv32i.xdc        Clock constraint
Makefile         Portable simulation entry point
```

## Author

Vasist Vikas Reddy T. · B.E. Electronics and Communication Engineering · CBIT (expected June 2027)

[LinkedIn](https://www.linkedin.com/in/vasist-vikas-reddy-3b2179303/)
