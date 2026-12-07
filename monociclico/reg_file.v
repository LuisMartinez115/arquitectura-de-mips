module reg_file (
    input  wire        clk,
    input  wire        we3,       // Habilitación de escritura
    input  wire [4:0]  ra1,       // Dirección de lectura 1 (rs)
    input  wire [4:0]  ra2,       // Dirección de lectura 2 (rt)
    input  wire [4:0]  wa3,       // Dirección de escritura (rt o rd)
    input  wire [31:0] wd3,       // Dato a escribir
    output wire [31:0] rd1,       // Dato leído 1
    output wire [31:0] rd2        // Dato leído 2
);

    reg [31:0] rf [0:31];

    // Escritura síncrona en flanco positivo de reloj (protegiendo $0)
    always @(posedge clk) begin
        if (we3 && (wa3 != 5'd0)) begin
            rf[wa3] <= wd3;
        end
    end

    // Lectura combinacional ($0 siempre devuelve 0)
    assign rd1 = (ra1 == 5'd0) ? 32'd0 : rf[ra1];
    assign rd2 = (ra2 == 5'd0) ? 32'd0 : rf[ra2];

endmodule