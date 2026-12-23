`timescale 1ns / 1ps
module alu (
    input  [31:0] A,
    input  [31:0] B,
    input  [3:0]  alu_ctrl,
    output reg [31:0] result,
    output wire       zero
);

    localparam ADD  = 4'b0000;
    localparam SUB  = 4'b0001;
    localparam AND  = 4'b0010;
    localparam OR   = 4'b0011;
    localparam XOR  = 4'b0100;
    localparam SLL  = 4'b0101;
    localparam SRL  = 4'b0110;
    localparam SRA  = 4'b0111;
    localparam SLT  = 4'b1000;
    localparam SLTU = 4'b1001;

    always @(*) begin
        case (alu_ctrl)
            ADD  : result = A + B;
            SUB  : result = A - B;
            AND  : result = A & B;
            OR   : result = A | B;
            XOR  : result = A ^ B;
            SLL  : result = A << B[4:0];
            SRL  : result = A >> B[4:0];
            SRA  : result = $signed(A) >>> B[4:0];
            SLT  : result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
            SLTU : result = (A < B)                   ? 32'd1 : 32'd0;
            default: result = 32'b0;
        endcase
    end

    assign zero = (result == 32'b0);

endmodule
