module inst_mem (
    input  wire [31:0] pc,
    output wire [31:0] instr
);

    reg [31:0] mem [0:63]; // 64 palabras = 256 bytes

    assign instr = mem[pc[7:2]];

endmodule