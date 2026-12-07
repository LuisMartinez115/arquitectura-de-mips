`timescale 1ns/1ps

module tb_mips_pipelined;

    reg         clk;
    reg         rst;
    wire [31:0] pc_out;
    wire [31:0] alu_result_m;
    wire [31:0] write_data_m;
    wire        mem_write_m;

    mips_pipelined uut (
        .clk          (clk),
        .rst          (rst),
        .pc_out       (pc_out),
        .alu_result_m (alu_result_m),
        .write_data_m (write_data_m),
        .mem_write_m  (mem_write_m)
    );

    // Reloj de 10 ns (periodo 20 ns -> 50 MHz)
    always #10 clk = ~clk;

    initial begin
        clk = 1'b0;
        rst = 1'b1;

        #25;
        rst = 1'b0;

        // Tiempo suficiente para que varias instrucciones recorran las 5 etapas
        #260;
        $stop;
    end

endmodule