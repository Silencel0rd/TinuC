// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: ALU.sv
//
// Descripcion: En este código SystemVerilog se va a programar la Unidad
//					 Aritmeticológica
//
// --------------------------------------------------------------------
// Versión: V2.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------


module ALU (A, B, ALUControl, ALUresult, Zero);

    input  logic [31:0] A;
    input  logic [31:0] B;
    input  logic [4:0]  ALUControl;
    output logic [31:0] ALUresult;
    output logic        Zero;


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
            OP_ADD:  ALUresult= A+B;
            OP_SUB:  ALUresult= A-B;
            OP_AND:  ALUresult= A & B;
            OP_OR:   ALUresult = A|B;
            OP_XOR:  ALUresult = A^B;
            OP_SLT:  ALUresult =($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
            OP_SLTU: ALUresult =(A < B) ? 32'd1 : 32'd0;
            OP_SLL:  ALUresult = A << B[4:0];
            OP_SRL:  ALUresult = A >> B[4:0];
            OP_SRA:  ALUresult = $signed(A) >>> B[4:0];
				OP_JALR: ALUresult = (A + B) & 32'hFFFFFFFE;
            default: ALUresult = 32'd0;
        endcase
    end

    assign Zero = (ALUresult == 32'd0);

endmodule
