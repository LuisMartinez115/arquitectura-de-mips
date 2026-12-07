module id_ex_reg (
    input  wire        clk,
    input  wire        rst,
    input  wire        flush,

    // Control para WB, MEM y EX
    input  wire        regwrite_in,
    input  wire        memtoreg_in,
    input  wire        memwrite_in,
    input  wire        branch_in,
    input  wire        alusrc_in,
    input  wire        regdst_in,
    input  wire [2:0]  alucontrol_in,

    // Datos y direcciones de registros
    input  wire [31:0] rd1_in,
    input  wire [31:0] rd2_in,
    input  wire [31:0] signimm_in,
    input  wire [31:0] pc_plus4_in,
    input  wire [4:0]  rs_in,
    input  wire [4:0]  rt_in,
    input  wire [4:0]  rd_in,

    // Salidas hacia EX
    output reg         regwrite_out,
    output reg         memtoreg_out,
    output reg         memwrite_out,
    output reg         branch_out,
    output reg         alusrc_out,
    output reg         regdst_out,
    output reg  [2:0]  alucontrol_out,
    output reg  [31:0] rd1_out,
    output reg  [31:0] rd2_out,
    output reg  [31:0] signimm_out,
    output reg  [31:0] pc_plus4_out,
    output reg  [4:0]  rs_out,
    output reg  [4:0]  rt_out,
    output reg  [4:0]  rd_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            regwrite_out   <= 1'b0;
            memtoreg_out   <= 1'b0;
            memwrite_out   <= 1'b0;
            branch_out     <= 1'b0;
            alusrc_out     <= 1'b0;
            regdst_out     <= 1'b0;
            alucontrol_out <= 3'b000;
            rd1_out        <= 32'd0;
            rd2_out        <= 32'd0;
            signimm_out    <= 32'd0;
            pc_plus4_out   <= 32'd0;
            rs_out         <= 5'd0;
            rt_out         <= 5'd0;
            rd_out         <= 5'd0;
        end else if (flush) begin
            regwrite_out   <= 1'b0;
            memtoreg_out   <= 1'b0;
            memwrite_out   <= 1'b0;
            branch_out     <= 1'b0;
            alusrc_out     <= 1'b0;
            regdst_out     <= 1'b0;
            alucontrol_out <= 3'b000;
            rd1_out        <= 32'd0;
            rd2_out        <= 32'd0;
            signimm_out    <= 32'd0;
            pc_plus4_out   <= 32'd0;
            rs_out         <= 5'd0;
            rt_out         <= 5'd0;
            rd_out         <= 5'd0;
        end else begin
            regwrite_out   <= regwrite_in;
            memtoreg_out   <= memtoreg_in;
            memwrite_out   <= memwrite_in;
            branch_out     <= branch_in;
            alusrc_out     <= alusrc_in;
            regdst_out     <= regdst_in;
            alucontrol_out <= alucontrol_in;
            rd1_out        <= rd1_in;
            rd2_out        <= rd2_in;
            signimm_out    <= signimm_in;
            pc_plus4_out   <= pc_plus4_in;
            rs_out         <= rs_in;
            rt_out         <= rt_in;
            rd_out         <= rd_in;
        end
    end

endmodule