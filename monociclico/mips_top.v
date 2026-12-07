module mips_top (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] pc_out,
    output wire [31:0] alu_result,
    output wire [31:0] write_data,
    output wire        mem_write
);

    wire [31:0] pc_f, pc_next_f, pc_plus4_f, pc_branch_f;
    wire [31:0] instr_f;
    wire [31:0] signimm_d, signimm_sh_d;
    wire [31:0] rd1_d, rd2_d, srcb_e, aluout_e, readdata_m, result_w;
    wire [4:0]  writereg_e;
    wire        zero_e;

    wire        memtoreg_c, memwrite_c, pcsrc_c, alusrc_c, regdst_c, regwrite_c;
    wire [2:0]  alucontrol_c;

    assign pc_out     = pc_f;
    assign alu_result = aluout_e;
    assign write_data = rd2_d;
    assign mem_write  = memwrite_c;

    // Cálculo de PC + 4 y dirección de salto beq
    assign pc_plus4_f   = pc_f + 32'd4;
    assign signimm_sh_d = {signimm_d[29:0], 2'b00};
    assign pc_branch_f  = pc_plus4_f + signimm_sh_d;
    assign pc_next_f    = pcsrc_c ? pc_branch_f : pc_plus4_f;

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

    control_unit u_ctrl (
        .op         (instr_f[31:26]),
        .funct      (instr_f[5:0]),
        .zero       (zero_e),
        .memtoreg   (memtoreg_c),
        .memwrite   (memwrite_c),
        .pcsrc      (pcsrc_c),
        .alusrc     (alusrc_c),
        .regdst     (regdst_c),
        .regwrite   (regwrite_c),
        .alucontrol (alucontrol_c)
    );

    // Mux RegDst: rt (20:16) para Tipo I / lw, rd (15:11) para Tipo R
    assign writereg_e = regdst_c ? instr_f[15:11] : instr_f[20:16];

    reg_file u_rf (
        .clk (clk),
        .we3 (regwrite_c),
        .ra1 (instr_f[25:21]),
        .ra2 (instr_f[20:16]),
        .wa3 (writereg_e),
        .wd3 (result_w),
        .rd1 (rd1_d),
        .rd2 (rd2_d)
    );

    sign_extend u_se (
        .imm_in  (instr_f[15:0]),
        .imm_out (signimm_d)
    );

    // Mux ALUSrc: rd2 para Tipo R / beq, signimm para addi / lw / sw
    assign srcb_e = alusrc_c ? signimm_d : rd2_d;

    alu_32 u_alu (
        .srca       (rd1_d),
        .srcb       (srcb_e),
        .alucontrol (alucontrol_c),
        .aluout     (aluout_e),
        .zero       (zero_e)
    );

    data_mem u_dmem (
        .clk  (clk),
        .we   (memwrite_c),
        .addr (aluout_e),
        .wd   (rd2_d),
        .rd   (readdata_m)
    );

    // Mux MemtoReg: aluout para aritmética/lógica, readdata para lw
    assign result_w = memtoreg_c ? readdata_m : aluout_e;

endmodule