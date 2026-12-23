`timescale 1ns / 1ps
// ============================================================
// RV32I Register File
// 32 registers x 32-bit wide (x0 to x31)
// x0 is hardwired to 0 (always reads 0, writes ignored)
// Synchronous write, asynchronous read
// Two read ports, one write port
// ============================================================
module register_file (
    input         clk,
    input         rst,
    input         we,            // write enable
    input  [4:0]  raddr1,        // read address port 1 (rs1)
    input  [4:0]  raddr2,        // read address port 2 (rs2)
    input  [4:0]  waddr,         // write address       (rd)
    input  [31:0] wdata,         // write data
    output [31:0] rdata1,        // read data port 1
    output [31:0] rdata2         // read data port 2
);

    reg [31:0] regs [0:31];
    integer i;

    // Synchronous write, synchronous reset
// In register_file module, in the reset block:
always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] <= 32'b0;
        
        // ✅ ADD THESE TEST VALUES
        regs[1] <= 32'h00000005;  // x1 = 5
        regs[2] <= 32'h0000000A;  // x2 = 10
        regs[3] <= 32'h00000003;  // x3 = 3
    end
    else if (we && waddr != 5'b0) begin
        regs[waddr] <= wdata;
    end
end
    // Asynchronous read
    // x0 always returns 0
    assign rdata1 = (raddr1 == 5'b0) ? 32'b0 : regs[raddr1];
    assign rdata2 = (raddr2 == 5'b0) ? 32'b0 : regs[raddr2];

endmodule
