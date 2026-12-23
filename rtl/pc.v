`timescale 1ns / 1ps
// ============================================================
// RV32I Program Counter (PC)
// 32-bit, word aligned (increments by 4)
// Updates only when pc_write is high
// Resets to 0x00000000
// ============================================================
module pc (
    input         clk,
    input         rst,
    input         pc_write,      // enable PC update
    input  [31:0] pc_next,       // next PC value
    output reg [31:0] pc_out     // current PC value
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc_out <= 32'h00000000;
        else if (pc_write)
            pc_out <= pc_next;
    end

endmodule

