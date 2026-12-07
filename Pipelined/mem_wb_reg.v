module mem_wb_reg (
    input  wire        clk,
    input  wire        rst,

    // Control para WB
    input  wire        regwrite_in,
    input  wire        memtoreg_in,

    // Datos desde MEM
    input  wire [31:0] readdata_in,
    input  wire [31:0] aluout_in,
    input  wire [4:0]  writereg_in,

    // Salidas hacia WB
    output reg         regwrite_out,
    output reg         memtoreg_out,
    output reg  [31:0] readdata_out,
    output reg  [31:0] aluout_out,
    output reg  [4:0]  writereg_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            regwrite_out <= 1'b0;
            memtoreg_out <= 1'b0;
            readdata_out <= 32'd0;
            aluout_out   <= 32'd0;
            writereg_out <= 5'd0;
        end else begin
            regwrite_out <= regwrite_in;
            memtoreg_out <= memtoreg_in;
            readdata_out <= readdata_in;
            aluout_out   <= aluout_in;
            writereg_out <= writereg_in;
        end
    end

endmodule