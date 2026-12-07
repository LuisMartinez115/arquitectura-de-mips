module ex_mem_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        flush,

    // Control para WB y MEM
    input  wire        regwrite_in,
    input  wire        memtoreg_in,
    input  wire        memwrite_in,
    input  wire        branch_in,

    // Datos desde EX
    input  wire        zero_in,
    input  wire [31:0] aluout_in,
    input  wire [31:0] writedata_in,
    input  wire [4:0]  writereg_in,
    input  wire [31:0] pc_branch_in,

    // Salidas hacia MEM
    output reg         regwrite_out,
    output reg         memtoreg_out,
    output reg         memwrite_out,
    output reg         branch_out,
    output reg         zero_out,
    output reg  [31:0] aluout_out,
    output reg  [31:0] writedata_out,
    output reg  [4:0]  writereg_out,
    output reg  [31:0] pc_branch_out
);

   always @(posedge clk or posedge rst) begin
        if (rst) begin
            regwrite_out  <= 1'b0;
            memtoreg_out  <= 1'b0;
            memwrite_out  <= 1'b0;
            branch_out    <= 1'b0;
            zero_out      <= 1'b0;
            aluout_out    <= 32'd0;
            writedata_out <= 32'd0;
            writereg_out  <= 5'd0;
            pc_branch_out <= 32'd0;
        end else if (flush) begin
            regwrite_out  <= 1'b0;
            memtoreg_out  <= 1'b0;
            memwrite_out  <= 1'b0;
            branch_out    <= 1'b0;
            zero_out      <= 1'b0;
            aluout_out    <= 32'd0;
            writedata_out <= 32'd0;
            writereg_out  <= 5'd0;
            pc_branch_out <= 32'd0;
        end else begin
            regwrite_out  <= regwrite_in;
            memtoreg_out  <= memtoreg_in;
            memwrite_out  <= memwrite_in;
            branch_out    <= branch_in;
            zero_out      <= zero_in;
            aluout_out    <= aluout_in;
            writedata_out <= writedata_in;
            writereg_out  <= writereg_in;
            pc_branch_out <= pc_branch_in;
        end
    end
endmodule