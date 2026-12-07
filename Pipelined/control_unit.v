module control_unit (
    input  wire [5:0] op,          // instr[31:26]
    input  wire [5:0] funct,       // instr[5:0]
    output wire       memtoreg,
    output wire       memwrite,
    output wire       branch,      // Viaja por ID/EX y EX/MEM hasta MEM
    output wire       alusrc,
    output wire       regdst,
    output wire       regwrite,
    output reg  [2:0] alucontrol
);

    wire [1:0] aluop;
    reg  [7:0] controls;

    // 8 bits exactos: {regwrite, regdst, alusrc, branch, memwrite, memtoreg, aluop[1:0]}
    assign {regwrite, regdst, alusrc, branch, memwrite, memtoreg, aluop} = controls;

    // 1. DECODIFICADOR PRINCIPAL (Main Decoder)
    always @(*) begin
        case (op)
            6'b000000: controls = 8'b1_1_0_0_0_0_10; // Tipo R (add, sub, and, or, slt)
            6'b100011: controls = 8'b1_0_1_0_0_1_00; // lw
            6'b101011: controls = 8'b0_0_1_0_1_0_00; // sw
            6'b000100: controls = 8'b0_0_0_1_0_0_01; // beq
            6'b001000: controls = 8'b1_0_1_0_0_0_00; // addi
            default:   controls = 8'b0_0_0_0_0_0_00; // NOP / No soportada
        endcase
    end

    // 2. DECODIFICADOR DE ALU (ALU Decoder)
    always @(*) begin
        case (aluop)
            2'b00: alucontrol = 3'b010; // Suma (addi, lw, sw)
            2'b01: alucontrol = 3'b110; // Resta (beq)
            default: begin              // Tipo R
                case (funct)
                    6'b100000: alucontrol = 3'b010; // add
                    6'b100010: alucontrol = 3'b110; // sub
                    6'b100100: alucontrol = 3'b000; // and
                    6'b100101: alucontrol = 3'b001; // or
                    6'b101010: alucontrol = 3'b111; // slt
                    default:   alucontrol = 3'b000;
                endcase
            end
        endcase
    end

endmodule