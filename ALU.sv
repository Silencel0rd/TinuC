module ALU (
    input  logic [31:0] A,
    input  logic [31:0] B,
    input  logic [4:0]  ALUControl,
    output logic [31:0] result,
    output logic        Zero
);

    // Códigos internos que deberá usar la unidad de control.
	localparam logic [4:0] OP_ADD  = 5'd0;  // ADD, ADDI, LW, SW, LUI, AUIPC, JAL
   localparam logic [4:0] OP_SUB  = 5'd1;  // SUB, BEQ, BNE
   localparam logic [4:0] OP_AND  = 5'd2;  // AND, ANDI
   localparam logic [4:0] OP_OR   = 5'd3;  // OR, ORI
   localparam logic [4:0] OP_XOR  = 5'd4;  // XOR, XORI
   localparam logic [4:0] OP_SLT  = 5'd5;  // SLT, SLTI, BLT, BGE
   localparam logic [4:0] OP_SLTU = 5'd6;  // SLTU, SLTIU, BLTU, BGEU
   localparam logic [4:0] OP_SLL  = 5'd7;  // SLL, SLLI
   localparam logic [4:0] OP_SRL  = 5'd8;  // SRL, SRLI
   localparam logic [4:0] OP_SRA  = 5'd9;  // SRA, SRAI
   localparam logic [4:0] OP_JALR = 5'd10; // JALR (destino del salto)
    always_comb begin
        case (ALUControl)
            OP_ADD:  result= A+B;
            OP_SUB:  result= A-B;
            OP_AND:  result= A & B;
            OP_OR:   result = A|B;
            OP_XOR:  result = A^B;
            OP_SLT:  result =($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
            OP_SLTU: result =(A < B) ? 32'd1 : 32'd0;
            OP_SLL:  result = A << B[4:0];
            OP_SRL:  result = A >> B[4:0];
            OP_SRA:  result = $signed(A) >>> B[4:0];
            default: result = 32'd0;
        endcase
    end

    assign Zero = (result == 32'd0);

endmodule
