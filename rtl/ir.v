`timescale 1ns / 1ps

// ============================================================
// RV32I Instruction Register (IR)
// Holds the currently fetched 32-bit instruction
// Updated only when ir_write is high (during IF stage)
//
// RV32I Instruction Fields decoded as wires:
//   opcode  = instr[6:0]
//   rd      = instr[11:7]
//   funct3  = instr[14:12]
//   rs1     = instr[19:15]
//   rs2     = instr[24:20]
//   funct7  = instr[31:25]
//
// These decoded fields are used directly by the control unit
// ============================================================
module ir (
    input         clk,
    input         rst,
    input         ir_write,
    input  [31:0] instr_in,
    output reg [31:0] instr_out
);

    // Decoded fields
    wire [6:0] opcode = instr_out[6:0];
    wire [4:0] rd     = instr_out[11:7];
    wire [2:0] funct3 = instr_out[14:12];
    wire [4:0] rs1    = instr_out[19:15];
    wire [4:0] rs2    = instr_out[24:20];
    wire [6:0] funct7 = instr_out[31:25];

    always @(posedge clk or posedge rst) begin
        if (rst)
            instr_out <= 32'h00000013; // reset to NOP (addi x0,x0,0)
        else if (ir_write)
            instr_out <= instr_in;
    end

endmodule


