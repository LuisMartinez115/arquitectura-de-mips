module if_id_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall,        // 1: congela el registro (mantiene valor actual)
    input  wire        flush,        // 1: limpia la instrucción (inyecta NOP = 32'd0)
    input  wire [31:0] pc_plus4_in,
    input  wire [31:0] instr_in,
    output reg  [31:0] pc_plus4_out,
    output reg  [31:0] instr_out
);

   always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc_plus4_out <= 32'd0;
            instr_out    <= 32'd0;
        end else if (flush) begin
            pc_plus4_out <= 32'd0;
            instr_out    <= 32'd0;
        end else if (!stall) begin
            pc_plus4_out <= pc_plus4_in;
            instr_out    <= instr_in;
        end
    end

endmodule