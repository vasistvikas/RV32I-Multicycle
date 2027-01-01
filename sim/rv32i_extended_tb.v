`timescale 1ns/1ps
module rv32i_extended_tb;
    reg clk = 0, rst = 0;
    wire alive;
    riscv_top uut(.clk(clk), .rst(rst), .alive(alive));
    always #5 clk = ~clk;
    integer errors = 0;

    function [31:0] i_type;
        input [11:0] imm;
        input [4:0] rs1;
        input [2:0] funct3;
        input [4:0] rd;
        input [6:0] opcode;
        begin i_type = {imm,rs1,funct3,rd,opcode}; end
    endfunction
    function [31:0] r_type;
        input [6:0] funct7;
        input [4:0] rs2, rs1;
        input [2:0] funct3;
        input [4:0] rd;
        begin r_type = {funct7,rs2,rs1,funct3,rd,7'b0110011}; end
    endfunction
    function [31:0] sw;
        input [11:0] imm;
        input [4:0] rs2, rs1;
        begin sw = {imm[11:5],rs2,rs1,3'b010,imm[4:0],7'b0100011}; end
    endfunction
    task check;
        input [31:0] actual, expected;
        input [255:0] label;
        begin
            if (actual !== expected) begin
                $display("FAIL %-0s actual=%h expected=%h", label, actual, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        // Wait for the ROM's own initialization before injecting a separate program.
        #1 rst = 1;
        uut.dp.imem.mem[0]  = i_type(12'hff8,0,0,1,7'h13);  // addi x1,x0,-8
        uut.dp.imem.mem[1]  = i_type(3,0,0,2,7'h13);
        uut.dp.imem.mem[2]  = i_type(3,0,0,3,7'h13);
        uut.dp.imem.mem[3]  = r_type(0,2,1,4,4);             // xor
        uut.dp.imem.mem[4]  = r_type(0,2,1,2,5);             // slt
        uut.dp.imem.mem[5]  = r_type(0,2,1,3,6);             // sltu
        uut.dp.imem.mem[6]  = r_type(0,3,2,1,7);             // sll
        uut.dp.imem.mem[7]  = r_type(0,3,1,5,8);             // srl
        uut.dp.imem.mem[8]  = r_type(7'h20,3,1,5,9);         // sra
        uut.dp.imem.mem[9]  = i_type(99,0,0,0,7'h13);        // ignored x0 write
        uut.dp.imem.mem[10] = i_type(8,2,6,10,7'h13);        // ori
        uut.dp.imem.mem[11] = i_type(7,10,7,11,7'h13);       // andi
        uut.dp.imem.mem[12] = i_type(12'hfff,10,4,12,7'h13); // xori
        uut.dp.imem.mem[13] = i_type(0,1,2,13,7'h13);        // slti
        uut.dp.imem.mem[14] = i_type(1,1,3,14,7'h13);        // sltiu
        uut.dp.imem.mem[15] = i_type(4,2,1,15,7'h13);        // slli
        uut.dp.imem.mem[16] = i_type(4,1,5,16,7'h13);        // srli
        uut.dp.imem.mem[17] = i_type(12'h404,1,5,17,7'h13);  // srai
        uut.dp.imem.mem[18] = sw(4,15,0);
        uut.dp.imem.mem[19] = i_type(4,0,2,18,7'h03);        // lw
        uut.dp.imem.mem[20] = sw(5,2,0);                     // unaligned store ignored
        uut.dp.imem.mem[21] = i_type(5,0,2,19,7'h03);        // unaligned load returns 0
        uut.dp.imem.mem[22] = sw(1024,2,0);                  // outside memory
        uut.dp.imem.mem[23] = i_type(1024,0,2,20,7'h03);
        repeat (2) @(negedge clk);
        rst = 0;
        repeat (120) @(negedge clk);

        check(uut.dp.rf.regs[0],0,"x0");
        check(uut.dp.rf.regs[1],32'hfffffff8,"negative addi");
        check(uut.dp.rf.regs[2],3,"addi");
        check(uut.dp.rf.regs[3],3,"addi x3");
        check(uut.dp.rf.regs[4],32'hfffffffb,"xor");
        check(uut.dp.rf.regs[5],1,"slt signed");
        check(uut.dp.rf.regs[6],0,"sltu unsigned");
        check(uut.dp.rf.regs[7],24,"sll");
        check(uut.dp.rf.regs[8],32'h1fffffff,"srl");
        check(uut.dp.rf.regs[9],32'hffffffff,"sra");
        check(uut.dp.rf.regs[10],11,"ori");
        check(uut.dp.rf.regs[11],3,"andi");
        check(uut.dp.rf.regs[12],32'hfffffff4,"xori");
        check(uut.dp.rf.regs[13],1,"slti");
        check(uut.dp.rf.regs[14],0,"sltiu");
        check(uut.dp.rf.regs[15],48,"slli");
        check(uut.dp.rf.regs[16],32'h0fffffff,"srli");
        check(uut.dp.rf.regs[17],32'hffffffff,"srai");
        check(uut.dp.rf.regs[18],48,"aligned lw");
        check(uut.dp.rf.regs[19],0,"unaligned lw");
        check(uut.dp.rf.regs[20],0,"out-of-range lw");
        check(uut.dp.dmem.mem[1],48,"aligned store retained");
        check(uut.dp.dmem.mem[0],0,"out-of-range store ignored");
        check(uut.dp.pc_out,96,"PC after 24 instructions");
        if (errors) $fatal(1,"%0d extended checks failed", errors);
        $display("PASS: all 24 extended checks");
        $finish;
    end

    initial begin #2000; $fatal(1,"Timeout"); end
endmodule
