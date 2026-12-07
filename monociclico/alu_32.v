module alu_32 (
    input  wire [31:0] srca,
    input  wire [31:0] srcb,
    input  wire [2:0]  alucontrol,
    output reg  [31:0] aluout,
    output wire        zero
);

    always @(*) begin
        case (alucontrol)
            3'b000:  aluout = srca & srcb;                      // AND
            3'b001:  aluout = srca | srcb;                      // OR
            3'b010:  aluout = srca + srcb;                      // ADD / ADDI / LW / SW
            3'b110:  aluout = srca - srcb;                      // SUB / BEQ
            3'b111:  aluout = ($signed(srca) < $signed(srcb))   // SLT (con signo)
                              ? 32'd1 : 32'd0;
            default: aluout = 32'd0;
        endcase
    end

    assign zero = (aluout == 32'd0);

endmodule