`timescale 1ns / 1ps

module control_unit (
    input  wire        clk, 
    input  wire        rst,

    input  wire [6:0]  opcode,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,
    input  wire        zero,

    output reg         pc_write,
    output reg         ir_write,
    output reg         reg_write,
    output reg         mem_write,
    output reg         mem_read,
    output reg         load_A,
    output reg         load_B,
    output reg         load_MDR,
    output reg load_ALUout,
    output reg         alu_src_a,
    output reg  [1:0]  alu_src_b,
    output reg  [3:0]  alu_ctrl,
    output reg  [1:0]  pc_src,
    output reg         mem_to_reg
);

    // =========================
    // STATES
    // =========================
    localparam IF  = 3'd0;
    localparam ID  = 3'd1;
    localparam EX  = 3'd2;
    localparam MEM = 3'd3;
    localparam WB  = 3'd4;

    // =========================
    // OPCODES
    // =========================
    localparam OP_R       = 7'b0110011;
    localparam OP_I       = 7'b0010011;
    localparam OP_LOAD    = 7'b0000011;
    localparam OP_STORE   = 7'b0100011;
    localparam OP_BRANCH  = 7'b1100011;
    localparam OP_JAL     = 7'b1101111;

    // =========================
    // ALU OPS
    // =========================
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

    reg [2:0] state, next_state;

    // =========================
    // ALU DECODER
    // =========================
    function [3:0] decode_alu;
        input [6:0] op;
        input [2:0] f3;
        input [6:0] f7;
        begin
            case (op)
                OP_R: begin
                    case (f3)
                        3'b000: decode_alu = (f7[5]) ? SUB : ADD;
                        3'b001: decode_alu = SLL;
                        3'b010: decode_alu = SLT;
                        3'b011: decode_alu = SLTU;
                        3'b100: decode_alu = XOR;
                        3'b101: decode_alu = (f7[5]) ? SRA : SRL;
                        3'b110: decode_alu = OR;
                        3'b111: decode_alu = AND;
                        default: decode_alu = ADD;
                    endcase
                end

                OP_I: begin
                    case (f3)
                        3'b000: decode_alu = ADD;
                        3'b001: decode_alu = SLL;
                        3'b010: decode_alu = SLT;
                        3'b011: decode_alu = SLTU;
                        3'b100: decode_alu = XOR;
                        3'b101: decode_alu = (f7[5]) ? SRA : SRL;
                        3'b110: decode_alu = OR;
                        3'b111: decode_alu = AND;
                        default: decode_alu = ADD;
                    endcase
                end

                OP_LOAD,
                OP_STORE,
                OP_JAL:   decode_alu = ADD;

                OP_BRANCH: decode_alu = SUB;

                default: decode_alu = ADD;
            endcase
        end
    endfunction

    // =========================
    // STATE REGISTER
    // =========================
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= IF;
        else
            state <= next_state;
    end

    // =========================
    // NEXT STATE
    // =========================
    always @(*) begin
        case (state)
            IF:  next_state = ID;
            ID:  next_state = EX;
            EX: next_state = MEM;
            MEM: next_state = WB;
            WB:  next_state = IF;
            default: next_state = IF;
        endcase
    end

    // =========================
    // OUTPUT LOGIC
    // =========================
    always @(*) begin
        // defaults
        pc_write   = 0;
        ir_write   = 0;
        reg_write  = 0;
        mem_write  = 0;
        mem_read   = 0;
        load_A     = 0;
        load_B     = 0;
        load_MDR   = 0;
        load_ALUout = 0;
        alu_src_a  = 0;
        alu_src_b  = 2'b00;
        alu_ctrl   = ADD;
        pc_src     = 2'b00;
        mem_to_reg = 0;

        case (state)

            // ========= IF =========
                IF: begin
                ir_write  = 1;
                pc_write  = 1;
                alu_src_a = 0;
                alu_src_b = 2'b01; // +4
                alu_ctrl  = ADD;
                pc_src    = 2'b00;
            end

            // ========= ID =========
ID: begin
    load_A = 1;
    load_B = 1;
end
            // ========= EX =========
EX: begin
    load_ALUout = 1;

    case (opcode)

        OP_R: begin
            alu_src_a = 1;
            alu_src_b = 2'b00;
            alu_ctrl  = decode_alu(opcode, funct3, funct7);
        end

        OP_I: begin
            alu_src_a = 1;
            alu_src_b = 2'b10;
            alu_ctrl  = decode_alu(opcode, funct3, funct7);
        end

        OP_LOAD,
        OP_STORE: begin
            alu_src_a = 1;
            alu_src_b = 2'b10;
            alu_ctrl  = ADD;
        end

        OP_BRANCH: begin
            alu_src_a = 1;
            alu_src_b = 2'b00;
            alu_ctrl  = SUB;
        end

        OP_JAL: begin
            // Fetch already advanced the PC. Save that return address.
            alu_src_a = 0;
            alu_src_b = 2'b11;
            alu_ctrl = ADD;
        end
        endcase
    end
    MEM: begin
        if (opcode == OP_LOAD && funct3 == 3'b010) begin
            mem_read = 1;
            load_MDR = 1;
        end
        if (opcode == OP_STORE && funct3 == 3'b010)
            mem_write = 1;
        if (opcode == OP_BRANCH &&
            ((funct3 == 3'b000 && zero) || (funct3 == 3'b001 && !zero))) begin
            pc_write = 1;
            pc_src = 2'b01;
        end
        if (opcode == OP_JAL) begin
            pc_write = 1;
            pc_src = 2'b10;
        end
    end
    WB: begin
        case (opcode)
            OP_R, OP_I, OP_JAL: reg_write = 1;
            OP_LOAD: begin
                reg_write = (funct3 == 3'b010);
                mem_to_reg = 1;
            end
        endcase
    end
    endcase
    end
endmodule
