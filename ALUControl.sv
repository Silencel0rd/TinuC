// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: ALUControl.sv
//
// Descripcion: Decodificador combinacional de operacion de la ALU.
//              Recibe ALUOp (formato/familia) y {Instruccion[30], Instruccion[14:12]},
//              y genera ALUControl (5 bits) para la ALU.
// --------------------------------------------------------------------
// Versión: V2.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------


module ALUControl (
    input  logic [1:0] ALUOp,     // Familia / formato indicado por Control
    input  logic [3:0] func_bus,  // {Instruccion[30], Instruccion[14:12]} -> {funct7[5], funct3}
    output logic [4:0] signalALUControl // Codigo de operacion de 5 bits hacia la ALU
);

    // Codigos de ALUOp (coincidentes con Control.sv)
    localparam logic [1:0] ALUOP_R      = 2'd0; // R-Format (0110011)
    localparam logic [1:0] ALUOP_I      = 2'd1; // I-Format inmediato (0010011)
    localparam logic [1:0] ALUOP_SUM    = 2'd2; // LW, SW, LUI, AUIPC (suma)
    localparam logic [1:0] ALUOP_BRANCH = 2'd3; // B-Format (1100011: BEQ, BNE...)

    // Codigos internos de operacion (coincidentes con ALU.sv)
    localparam logic [4:0] OP_ADD  = 5'd0;
    localparam logic [4:0] OP_SUB  = 5'd1;
    localparam logic [4:0] OP_AND  = 5'd2;
    localparam logic [4:0] OP_OR   = 5'd3;
    localparam logic [4:0] OP_XOR  = 5'd4;
    localparam logic [4:0] OP_SLT  = 5'd5;
    localparam logic [4:0] OP_SLTU = 5'd6;
    localparam logic [4:0] OP_SLL  = 5'd7;
    localparam logic [4:0] OP_SRL  = 5'd8;
    localparam logic [4:0] OP_SRA  = 5'd9;
    localparam logic [4:0] OP_JALR = 5'd10;

    // func_bus[3] = Instruccion[30] (bit 5 de funct7), func_bus[2:0] = Instruccion[14:12] (funct3)
    always_comb begin
        signalALUControl = OP_ADD;

        case (ALUOp)
            // 2'd0: R-Format -> {bit30, funct3}
            ALUOP_R: begin
                case (func_bus)
                    4'b0_000: signalALUControl = OP_ADD;  // ADD
                    4'b1_000: signalALUControl = OP_SUB;  // SUB
                    4'b0_111: signalALUControl = OP_AND;  // AND
                    4'b0_110: signalALUControl = OP_OR;   // OR
                    4'b0_100: signalALUControl = OP_XOR;  // XOR
                    4'b0_010: signalALUControl = OP_SLT;  // SLT
                    4'b0_011: signalALUControl = OP_SLTU; // SLTU
                    4'b0_001: signalALUControl = OP_SLL;  // SLL
                    4'b0_101: signalALUControl = OP_SRL;  // SRL
                    4'b1_101: signalALUControl = OP_SRA;  // SRA
                    default:  signalALUControl = OP_ADD;
                endcase
            end

            // 2'd1: I-Format inmediato -> {bit30, funct3}
            ALUOP_I: begin
                casez (func_bus)
                    4'b?_000: signalALUControl = OP_ADD;  // ADDI
                    4'b?_111: signalALUControl = OP_AND;  // ANDI
                    4'b?_110: signalALUControl = OP_OR;   // ORI
                    4'b?_100: signalALUControl = OP_XOR;  // XORI
                    4'b?_010: signalALUControl = OP_SLT;  // SLTI
                    4'b?_011: signalALUControl = OP_SLTU; // SLTIU
                    4'b0_001: signalALUControl = OP_SLL;  // SLLI
                    4'b0_101: signalALUControl = OP_SRL;  // SRLI
                    4'b1_101: signalALUControl = OP_SRA;  // SRAI
                    default:  signalALUControl = OP_ADD;
                endcase
            end

            // 2'd2: Sumas directas (LW, SW, LUI, AUIPC)
            ALUOP_SUM: begin
                signalALUControl = OP_ADD;
            end

            // 2'd3: Comparacion / salto condicional (BEQ, BNE)
            ALUOP_BRANCH: begin
                signalALUControl = OP_SUB;
            end

            default: signalALUControl = OP_ADD;
        endcase
    end

endmodule