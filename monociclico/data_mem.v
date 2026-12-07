module data_mem (
    input  wire        clk,
    input  wire        we,        // 1: escribir en memoria (sw)
    input  wire [31:0] addr,      // Dirección de byte (viene de aluout)
    input  wire [31:0] wd,        // Dato a guardar (viene de rd2)
    output wire [31:0] rd         // Dato leído (hacia mux MemtoReg en lw)
);

    reg [31:0] mem [0:63];

    // Escritura síncrona en flanco de subida
    always @(posedge clk) begin
        if (we) begin
            mem[addr[7:2]] <= wd;
        end
    end

    // Lectura combinacional
    assign rd = mem[addr[7:2]];

endmodule