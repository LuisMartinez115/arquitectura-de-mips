module inst_mem (
    input  wire [31:0] pc,
    output wire [31:0] instr
);

    reg [31:0] rom [0:63];
    integer i;

    initial begin
        for (i = 0; i < 64; i = i + 1) begin
            rom[i] = 32'h00000000;
        end

        // 0x00: addi $t0, $zero, 5     -> $t0 = 5
        rom[0] = 32'h20080005;
        // 0x04: addi $t1, $zero, 12    -> $t1 = 12
        rom[1] = 32'h2009000C;
        // 0x08: add  $t2, $t0, $t1     -> lee $t0 y $t1 recién calculados -> $t2 = 17 (0x11)
        rom[2] = 32'h01095020;
        // 0x0C: add  $t3, $t2, $t0     -> $t2 está en MEM (forwarda_e = 2'b10), $t0 en WB -> $t3 = 22 (0x16)
        rom[3] = 32'h01485820;
        // 0x10: sw   $t3, 4($zero)     -> $t3 viene adelantado desde MEM/WB hacia writedata_e
        rom[4] = 32'hAC0B0004;
    end

    assign instr = rom[pc[7:2]];

endmodule