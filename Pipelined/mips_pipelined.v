module mips_pipelined (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] pc_out,        // PC actual (Etapa IF)
    output wire [31:0] alu_result_m,  // Resultado ALU en etapa MEM
    output wire [31:0] write_data_m,  // Dato hacia RAM en etapa MEM
    output wire        mem_write_m    // Habilitación escritura RAM en etapa MEM
);

    // Etapa IF
    wire [31:0] pc_f, pc_next_f, pc_plus4_f, instr_f;

    // Etapa ID
    wire [31:0] pc_plus4_d, instr_d;
    wire [31:0] rd1_d, rd2_d, signimm_d;
    wire        regwrite_d, memtoreg_d, memwrite_d, branch_d, alusrc_d, regdst_d;
    wire [2:0]  alucontrol_d;

    // Etapa EX
    wire        regwrite_e, memtoreg_e, memwrite_e, branch_e, alusrc_e, regdst_e;
    wire [2:0]  alucontrol_e;
    wire [31:0] rd1_e, rd2_e, signimm_e, pc_plus4_e;
    wire [4:0]  rs_e, rt_e, rd_e, writereg_e;
    wire [31:0] srcb_e, aluout_e, signimm_sh_e, pc_branch_e;
    wire        zero_e;

    // Etapa MEM
    wire        regwrite_m, memtoreg_m, memwrite_m_int, branch_m, zero_m;
    wire [31:0] aluout_m, writedata_m, pc_branch_m, readdata_m;
    wire [4:0]  writereg_m;
    wire        pcsrc_m;

    // Etapa WB
    wire        regwrite_w, memtoreg_w;
    wire [31:0] readdata_w, aluout_w, result_w;
    wire [4:0]  writereg_w;

    // Salidas de monitoreo
    assign pc_out       = pc_f;
    assign alu_result_m = aluout_m;
    assign write_data_m = writedata_m;
    assign mem_write_m  = memwrite_m_int;

    // =========================================================================
    // ETAPA 1: INSTRUCTION FETCH (IF)
    // =========================================================================
    assign pcsrc_m    = branch_m & zero_m;
    assign pc_plus4_f = pc_f + 32'd4;
    assign pc_next_f  = pcsrc_m ? pc_branch_m : pc_plus4_f;

    pc_reg u_pc (
        .clk     (clk),
        .rst     (rst),
        .pc_next (pc_next_f),
        .pc      (pc_f)
    );

    inst_mem u_imem (
        .pc    (pc_f),
        .instr (instr_f)
    );

    if_id_reg u_if_id (
        .clk          (clk),
        .rst          (rst),
        .stall        (1'b0),
        .flush        (pcsrc_m),
        .pc_plus4_in  (pc_plus4_f),
        .instr_in     (instr_f),
        .pc_plus4_out (pc_plus4_d),
        .instr_out    (instr_d)
    );

    // =========================================================================
    // ETAPA 2: INSTRUCTION DECODE (ID)
    // =========================================================================
    control_unit u_ctrl (
        .op         (instr_d[31:26]),
        .funct      (instr_d[5:0]),
        .memtoreg   (memtoreg_d),
        .memwrite   (memwrite_d),
        .branch     (branch_d),
        .alusrc     (alusrc_d),
        .regdst     (regdst_d),
        .regwrite   (regwrite_d),
        .alucontrol (alucontrol_d)
    );

    reg_file u_rf (
        .clk (clk),
        .we3 (regwrite_w),
        .ra1 (instr_d[25:21]),
        .ra2 (instr_d[20:16]),
        .wa3 (writereg_w),
        .wd3 (result_w),
        .rd1 (rd1_d),
        .rd2 (rd2_d)
    );

    sign_extend u_se (
        .imm_in  (instr_d[15:0]),
        .imm_out (signimm_d)
    );

    id_ex_reg u_id_ex (
        .clk            (clk),
        .rst            (rst),
        .flush          (pcsrc_m),
        .regwrite_in    (regwrite_d),
        .memtoreg_in    (memtoreg_d),
        .memwrite_in    (memwrite_d),
        .branch_in      (branch_d),
        .alusrc_in      (alusrc_d),
        .regdst_in      (regdst_d),
        .alucontrol_in  (alucontrol_d),
        .rd1_in         (rd1_d),
        .rd2_in         (rd2_d),
        .signimm_in     (signimm_d),
        .pc_plus4_in    (pc_plus4_d),
        .rs_in          (instr_d[25:21]),
        .rt_in          (instr_d[20:16]),
        .rd_in          (instr_d[15:11]),
        .regwrite_out   (regwrite_e),
        .memtoreg_out   (memtoreg_e),
        .memwrite_out   (memwrite_e),
        .branch_out     (branch_e),
        .alusrc_out     (alusrc_e),
        .regdst_out     (regdst_e),
        .alucontrol_out (alucontrol_e),
        .rd1_out        (rd1_e),
        .rd2_out        (rd2_e),
        .signimm_out    (signimm_e),
        .pc_plus4_out   (pc_plus4_e),
        .rs_out         (rs_e),
        .rt_out         (rt_e),
        .rd_out         (rd_e)
    );

    // =========================================================================
    // ETAPA 3: EXECUTE (EX)
    // =========================================================================
    assign writereg_e   = regdst_e ? rd_e : rt_e;
    assign srcb_e       = alusrc_e ? signimm_e : rd2_e;
    assign signimm_sh_e = {signimm_e[29:0], 2'b00};
    assign pc_branch_e  = pc_plus4_e + signimm_sh_e;

    alu_32 u_alu (
        .srca       (rd1_e),
        .srcb       (srcb_e),
        .alucontrol (alucontrol_e),
        .aluout     (aluout_e),
        .zero       (zero_e)
    );

    ex_mem_reg u_ex_mem (
        .clk           (clk),
        .rst           (rst),
        .flush         (pcsrc_m),
        .regwrite_in   (regwrite_e),
        .memtoreg_in   (memtoreg_e),
        .memwrite_in   (memwrite_e),
        .branch_in     (branch_e),
        .zero_in       (zero_e),
        .aluout_in     (aluout_e),
        .writedata_in  (rd2_e),
        .writereg_in   (writereg_e),
        .pc_branch_in  (pc_branch_e),
        .regwrite_out  (regwrite_m),
        .memtoreg_out  (memtoreg_m),
        .memwrite_out  (memwrite_m_int),
        .branch_out    (branch_m),
        .zero_out      (zero_m),
        .aluout_out    (aluout_m),
        .writedata_out (writedata_m),
        .writereg_out  (writereg_m),
        .pc_branch_out (pc_branch_m)
    );

    // =========================================================================
    // ETAPA 4: MEMORY ACCESS (MEM)
    // =========================================================================
    data_mem u_dmem (
        .clk  (clk),
        .we   (memwrite_m_int),
        .addr (aluout_m),
        .wd   (writedata_m),
        .rd   (readdata_m)
    );

    mem_wb_reg u_mem_wb (
        .clk          (clk),
        .rst          (rst),
        .regwrite_in  (regwrite_m),
        .memtoreg_in  (memtoreg_m),
        .readdata_in  (readdata_m),
        .aluout_in    (aluout_m),
        .writereg_in  (writereg_m),
        .regwrite_out (regwrite_w),
        .memtoreg_out (memtoreg_w),
        .readdata_out (readdata_w),
        .aluout_out   (aluout_w),
        .writereg_out (writereg_w)
    );

    // =========================================================================
    // ETAPA 5: WRITE BACK (WB)
    // =========================================================================
    assign result_w = memtoreg_w ? readdata_w : aluout_w;

endmodule