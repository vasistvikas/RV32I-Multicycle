module riscv_top (
    input wire clk,
    input wire rst,
    output wire alive 
);

    // --- Internal wires ---
    wire pc_write, ir_write, reg_write, mem_write, mem_read;
    wire load_A, load_B, load_MDR, load_ALUout;
    wire alu_src_a, mem_to_reg;
    wire [1:0] alu_src_b, pc_src;
    wire [3:0] alu_ctrl;

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [6:0] funct7;
    wire zero;

    // --- Control Unit ---
    control_unit cu (
        .clk(clk),
        .rst(rst),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .zero(zero),
        .pc_write(pc_write),
        .ir_write(ir_write),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .load_A(load_A),
        .load_B(load_B),
        .load_MDR(load_MDR),
        .load_ALUout(load_ALUout),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .alu_ctrl(alu_ctrl),
        .pc_src(pc_src),
        .mem_to_reg(mem_to_reg)
    );

    // --- Datapath ---
    datapath dp (
        .clk(clk),
        .rst(rst),
        .pc_write(pc_write),
        .ir_write(ir_write),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .load_A(load_A),
        .load_B(load_B),
        .load_MDR(load_MDR),
        .load_ALUout(load_ALUout),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .alu_ctrl(alu_ctrl),
        .pc_src(pc_src),
        .mem_to_reg(mem_to_reg),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .zero(zero)

        
    );
assign alive = pc_write;
endmodule