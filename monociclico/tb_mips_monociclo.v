`timescale 1ns / 1ps

module tb_mips_monociclo ();

    reg         clk;
    reg         rst;
    wire [31:0] pc_out;
    wire [31:0] alu_result;
    wire [31:0] write_data;
    wire        mem_write;

    mips_top uut (
        .clk        (clk),
        .rst        (rst),
        .pc_out     (pc_out),
        .alu_result (alu_result),
        .write_data (write_data),
        .mem_write  (mem_write)
    );

    // Reloj de 50 MHz (período = 20 ns)
    always #10 clk = ~clk;

    initial begin
        // mem[0] (0x00): addi $t0, $zero, 5      -> $t0 = 5
        // mem[1] (0x04): addi $t1, $zero, 12     -> $t1 = 12
        // mem[2] (0x08): add  $t2, $t0, $t1      -> $t2 = 17 (0x11)
        // mem[3] (0x0C): sw   $t2, 4($zero)      -> RAM[1] = 17
        // mem[4] (0x10): lw   $t3, 4($zero)      -> $t3 = 17
        // mem[5] (0x14): beq  $t3, $t2, 1        -> 17 == 17: salta +1 instr (evita 0x18, va a 0x1C)
        // mem[6] (0x18): addi $t4, $zero, 99     -> Debe saltarse
        // mem[7] (0x1C): addi $t4, $zero, 25     -> $t4 = 25 (0x19)
		  
												//    op_code   rs    rt    dependiendo de op
        uut.u_imem.mem[0] = 32'h20080005; //001000_00000_01000_0000000000000101
        uut.u_imem.mem[1] = 32'h2009000C; //001000_00000_01001_0000000000001100
        uut.u_imem.mem[2] = 32'h01095020; //000000_01000_01001_01010_00000_100000
        uut.u_imem.mem[3] = 32'hAC0A0004; //101011_00000_01010_0000000000000100
        uut.u_imem.mem[4] = 32'h8C0B0004; //100011_00000_01011_0000000000000100
        uut.u_imem.mem[5] = 32'h116A0001; //000100_01011_01010_0000000000000001
        uut.u_imem.mem[6] = 32'h200C0063; //001000_00000_01100_0000000001100011
        uut.u_imem.mem[7] = 32'h200C0019; //001000_00000_01100_0000000000011001

        clk = 1'b0;
        rst = 1'b1;
        #25;
        rst = 1'b0;

        #200; // 10 ciclos de reloj
        $stop;
    end

endmodule