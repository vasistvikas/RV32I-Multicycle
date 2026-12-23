`timescale 1ns / 1ps
module temp_regs (
    input         clk,
    input         rst,
    input         load_A,
    input         load_B,
    input         load_MDR,
    input         load_ALUout,
    input  [31:0] in_A,
    input  [31:0] in_B,
    input  [31:0] in_ALUout,
    input  [31:0] in_MDR,
    output reg [31:0] A,
    output reg [31:0] B,
    output reg [31:0] ALUout,
    output reg [31:0] MDR
);

    // Register A - holds value when load_A is low
    always @(posedge clk or posedge rst) begin
        if (rst)
            A <= 32'b0;
        else if (load_A)
            A <= in_A;
        // else: A holds its previous value
    end

    // Register B - holds value when load_B is low
    always @(posedge clk or posedge rst) begin
        if (rst)
            B <= 32'b0;
        else if (load_B)
            B <= in_B;
    end

    // Register ALUout - holds value when load_ALUout is low
    always @(posedge clk or posedge rst) begin
        if (rst)
            ALUout <= 32'b0;
        else if (load_ALUout)
            ALUout <= in_ALUout;
    end

    // Register MDR - holds value when load_MDR is low
    always @(posedge clk or posedge rst) begin
        if (rst)
            MDR <= 32'b0;
        else if (load_MDR)
            MDR <= in_MDR;
    end

endmodule