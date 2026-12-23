`timescale 1ns / 1ps

module datapath (
    input  wire        clk,
    input  wire        rst,
    input wire load_ALUout,
    input  wire        pc_write,
    input  wire        ir_write,
    input  wire        reg_write,
    input  wire        mem_write,
    input  wire        mem_read,
    input  wire        load_A,
    input  wire        load_B,
    input  wire        load_MDR,
    input  wire        alu_src_a,
    input  wire [1:0]  alu_src_b,
    input  wire [3:0]  alu_ctrl,
    input  wire [1:0]  pc_src,
    input  wire        mem_to_reg,

    output wire [6:0]  opcode,
    output wire [2:0]  funct3,
    output wire [6:0]  funct7,
    output wire        zero
 
);

    wire [31:0] pc_out, pc_next;
    wire [31:0] instr, instr_out;
    wire [31:0] rdata1, rdata2;
    wire [31:0] A, B, ALUout, MDR;
    wire [31:0] alu_a, alu_b, alu_result;
    wire [31:0] mem_rdata, wb_data;

    // ✅ NEW: stable ALU result register
    wire [31:0] instruction_pc = pc_out - 32'd4;

    reg  [31:0] imm_se;

    assign opcode = instr_out[6:0];
    assign funct3 = instr_out[14:12];
    assign funct7 = instr_out[31:25];

    

    wire [4:0] rs1 = instr_out[19:15];
    wire [4:0] rs2 = instr_out[24:20];
    wire [4:0] rd  = instr_out[11:7];

    // ================= IMMEDIATE =================
    always @(*) begin
        case (opcode)
            7'b0000011, 7'b0010011, 7'b1100111:
                imm_se = {{20{instr_out[31]}}, instr_out[31:20]};
            7'b0100011:
                imm_se = {{20{instr_out[31]}}, instr_out[31:25], instr_out[11:7]};
            7'b1100011:
                imm_se = {{19{instr_out[31]}}, instr_out[31], instr_out[7], instr_out[30:25], instr_out[11:8], 1'b0};
            7'b1101111:
                imm_se = {{11{instr_out[31]}}, instr_out[31], instr_out[19:12], instr_out[20], instr_out[30:21], 1'b0};
            default:
                imm_se = 32'b0;
        endcase
    end

    // ================= MODULES =================
    pc pc_inst (.clk(clk), .rst(rst), .pc_write(pc_write), .pc_next(pc_next), .pc_out(pc_out));
    instruction_memory imem (.addr(pc_out), .instr(instr));
    ir ir_inst (.clk(clk), .rst(rst), .ir_write(ir_write), .instr_in(instr), .instr_out(instr_out));

    register_file rf (
        .clk(clk), .rst(rst), .we(reg_write),
        .raddr1(rs1), .raddr2(rs2),
        .waddr(rd), .wdata(wb_data),
        .rdata1(rdata1), .rdata2(rdata2)
    );

    // ================= ALU INPUT =================
    assign alu_a = (alu_src_a == 0) ? pc_out : A;

    assign alu_b = (alu_src_b == 2'b00) ? B :
                   (alu_src_b == 2'b01) ? 32'd4 :
                   (alu_src_b == 2'b10) ? imm_se :
                                         32'd0;

    alu alu_inst (.A(alu_a), .B(alu_b), .alu_ctrl(alu_ctrl), .result(alu_result), .zero());

    // ================= ✅ FIX: LATCH ALU RESULT =================

    // ================= TEMP REGS =================
        temp_regs tr (
            .clk(clk), .rst(rst),
            .load_A(load_A), .load_B(load_B),.load_ALUout(load_ALUout),  .load_MDR(load_MDR),
            .in_A(rdata1), .in_B(rdata2),
            .in_ALUout(alu_result),   
            .in_MDR(mem_rdata),
            .A(A), .B(B), .ALUout(ALUout), .MDR(MDR)
        );
    
    // ================= MEMORY =================
    data_memory dmem (
        .clk(clk),
        .we(mem_write),
        .re(mem_read),
        .addr(ALUout),
        .wdata(B),
        .rdata(mem_rdata)
    );

    // ================= PC =================
    // MEM uses the subtraction captured in EX, after the ALU inputs change.
    assign zero = (ALUout == 32'd0);
    assign pc_next = (pc_src == 2'b00) ? alu_result :
                     (instruction_pc + imm_se);
    assign wb_data = mem_to_reg ? MDR : ALUout;
endmodule
