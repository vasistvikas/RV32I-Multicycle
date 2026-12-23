# Multicycle RV32I subset in Verilog

A 32-bit teaching processor for Vivado 2025.2, targeting the Spartan-7 xc7s50csga324-1. Every instruction takes five clocks for fetch, decode, execute, memory and writeback. The default ROM adds 5 and 10, stores the sum and loads it into x7.

## Run the regression

From this directory in a Vivado command shell, run the following once to create the project.

    vivado -mode batch -source create_project.tcl

Open build/rv32i.xpr and select **Run Simulation → Run Behavioral Simulation**. Expect **PASS all 14 checks** at 620 ns. The testbench checks the ROM results, then injects BEQ, BNE and JAL into simulated instruction memory to verify forward and backward control flow and the return address.

## Design scope

- Register and immediate arithmetic, logic, shifts and comparisons, plus LW, SW, BEQ, BNE and JAL. This is a subset with no traps or illegal instruction detection. Use supported encodings only.
- Separate 1 KiB instruction and data memories. Invalid or unaligned fetches return NOP. Invalid word reads return zero and invalid stores are ignored.
- Active-high reset initializes x1, x2 and x3 to 5, 10 and 3. Data RAM retains its contents across reset.
- Fetch advances the PC before execution. Branch comparison uses the saved subtraction result. Relative targets use the instruction address, while JAL saves the advanced PC.
- The only output, alive, indicates a PC write. Synthesis may remove logic that cannot affect that signal. Use behavioral simulation to inspect registers and memory.

The XDC sets a 10 ns clock target only. Add verified board pin assignments and I/O standards for clk, rst and alive before generating a bitstream.
