`timescale 1ns / 1ps

// ============================================================
// RV32I Instruction Memory (ROM)
// Read-only, combinational (no clock)
// 32-bit instructions, word aligned
// Address is byte address, we read word (4 bytes) at a time
//
// Contains a small sample RV32I program:
//   0x00: addi x1, x0, 5     // x1 = 5
//   0x04: addi x2, x0, 10    // x2 = 10
//   0x08: add  x3, x1, x2    // x3 = x1 + x2 = 15
//   0x0C: sub  x4, x2, x1    // x4 = x2 - x1 = 5
//   0x10: and  x5, x1, x2    // x5 = x1 & x2
//   0x14: or   x6, x1, x2    // x6 = x1 | x2
//   0x18: sw   x3, 0(x0)     // mem[0] = x3
//   0x1C: lw   x7, 0(x0)     // x7 = mem[0]
// ============================================================
module instruction_memory (
    input  [31:0] addr,          // byte address from PC
    output [31:0] instr          // 32-bit instruction
);

    reg [31:0] mem [0:255];      // 256 words = 1KB

    integer i;
    initial begin
        // Initialize all to NOP (addi x0, x0, 0)
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'h00000013;

        // Sample RV32I program (real encoded instructions)
        // addi x1, x0, 5   -> imm=5, rs1=x0, funct3=000, rd=x1, opcode=0010011
        mem[0]  = 32'h00500093;
        // addi x2, x0, 10  -> imm=10, rs1=x0, funct3=000, rd=x2, opcode=0010011
        mem[1]  = 32'h00A00113;
        // add x3, x1, x2   -> funct7=0, rs2=x2, rs1=x1, funct3=000, rd=x3, opcode=0110011
        mem[2]  = 32'h002081B3;
        // sub x4, x2, x1   -> funct7=0100000, rs2=x1, rs1=x2, funct3=000, rd=x4
        mem[3]  = 32'h40110233;
        // and x5, x1, x2   -> funct7=0, rs2=x2, rs1=x1, funct3=111, rd=x5
        mem[4]  = 32'h0020F2B3;
        // or  x6, x1, x2   -> funct7=0, rs2=x2, rs1=x1, funct3=110, rd=x6
        mem[5]  = 32'h0020E333;
        // sw  x3, 0(x0)    -> imm=0, rs2=x3, rs1=x0, funct3=010, opcode=0100011
        mem[6]  = 32'h00302023;
        // lw  x7, 0(x0)    -> imm=0, rs1=x0, funct3=010, rd=x7, opcode=0000011
        mem[7]  = 32'h00002383;
    end

    // Word-aligned read: addr[31:2] gives word index
    assign instr = (addr[31:10] == 0 && addr[1:0] == 0) ? mem[addr[9:2]] : 32'h00000013;

endmodule

