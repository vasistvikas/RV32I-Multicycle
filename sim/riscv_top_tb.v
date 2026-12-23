`timescale 1ns/1ps
module riscv_top_tb;
    reg clk = 0, rst = 1;
    wire alive;
    riscv_top uut (.clk(clk), .rst(rst), .alive(alive));
    always #5 clk = ~clk;
    integer errors = 0;
    task check;
        input [31:0] actual, expected;
        input [159:0] label;
        begin
            if (actual !== expected) begin
                $display("FAIL %s got %h expected %h", label, actual, expected);
                errors = errors + 1;
            end
        end
    endtask
    initial begin
        repeat (2) @(negedge clk);
        rst = 0;
        repeat (40) @(negedge clk);
        check(uut.dp.rf.regs[0],0,"zero");
        check(uut.dp.rf.regs[1],5,"addi x1");
        check(uut.dp.rf.regs[2],10,"addi x2");
        check(uut.dp.rf.regs[3],15,"add");
        check(uut.dp.rf.regs[4],5,"sub");
        check(uut.dp.rf.regs[5],0,"and");
        check(uut.dp.rf.regs[6],15,"or");
        check(uut.dp.dmem.mem[0],15,"sw");
        check(uut.dp.rf.regs[7],15,"lw");
        uut.dp.imem.mem[8]  = 32'h00108463; // beq x1,x1,+8
        uut.dp.imem.mem[10] = 32'h00109463; // bne x1,x1,+8
        uut.dp.imem.mem[11] = 32'h0080046f; // jal x8,+8
        uut.dp.imem.mem[13] = 32'hfe209ce3; // bne x1,x2,-8
        repeat (5) @(negedge clk);
        check(uut.dp.pc_out,40,"taken beq");
        repeat (5) @(negedge clk);
        check(uut.dp.pc_out,44,"untaken bne");
        repeat (5) @(negedge clk);
        check(uut.dp.pc_out,52,"jal target");
        check(uut.dp.rf.regs[8],48,"jal link");
        repeat (5) @(negedge clk);
        check(uut.dp.pc_out,44,"backward bne");
        if (errors) $fatal(1, "%d checks failed", errors);
        $display("PASS all 14 checks");
        $finish;
    end
endmodule
