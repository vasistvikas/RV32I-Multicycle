`timescale 1ns / 1ps

module data_memory (
    input         clk,
    input         re,
    input         we,
    input  [31:0] addr,
    input  [31:0] wdata,
    output reg [31:0] rdata
);

    reg [31:0] mem [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1)
            mem[i] = 32'b0;
    end

always @(posedge clk) begin
    if (we && addr[31:10] == 0 && addr[1:0] == 0)
        mem[addr[9:2]] <= wdata;
end

// ✅ COMBINATIONAL READ
always @(*) begin
    if (re && addr[31:10] == 0 && addr[1:0] == 0)
        rdata = mem[addr[9:2]];
    else
        rdata = 32'b0;
end

endmodule
