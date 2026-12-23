// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: Control.sv
//
// Descripcion: En este código SystemVerilog se va a programar
//              la unidad de Control
//
// --------------------------------------------------------------------
// Versión: V1.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------
module Control (
    input  logic [6:0] opcode,    // Bits [6:0] de la instrucción
    output logic       Branch,
    output logic       MemRead,
    output logic       MemToReg,
    output logic [1:0] ALUOp,     // Indica el formato/familia a ALUControl
    output logic       MemWrite,
    output logic       ALUSrc,
    output logic       RegWrite,
    output logic [1:0] AuipcLui
);

    localparam logic [1:0] ALUOP_R      = 2'd0; // R-Format (0110011)
    localparam logic [1:0] ALUOP_I      = 2'd1; // I-Format inmediato (0010011)
    localparam logic [1:0] ALUOP_SUM    = 2'd2; // LW, SW, LUI, AUIPC (suma)
    localparam logic [1:0] ALUOP_BRANCH = 2'd3; // B-Format (1100011)

    always_comb begin
        // Valores por defecto
        Branch   = 1'b0;
        MemRead  = 1'b0;
        MemToReg = 1'b0;
        ALUOp    = ALUOP_SUM;
        MemWrite = 1'b0;
        ALUSrc   = 1'b0;
        RegWrite = 1'b0;
        AuipcLui = 2'd0;

        case (opcode)
            // R-Format: ADD, SUB, AND, OR, XOR, SLT, SLTU, SLL, SRL, SRA
            7'b0110011: begin
                ALUSrc   = 1'b0;
                RegWrite = 1'b1;
                ALUOp    = ALUOP_R;
            end

            // I-Format (inmediatos): ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI
            7'b0010011: begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                ALUOp    = ALUOP_I;
            end

            // I-Format (carga): LW
            7'b0000011: begin
                ALUSrc   = 1'b1;
                MemRead  = 1'b1;
                MemToReg = 1'b1;
                RegWrite = 1'b1;
                ALUOp    = ALUOP_SUM;
            end

            // S-Format (almacenamiento): SW
            7'b0100011: begin
                ALUSrc   = 1'b1;
                MemWrite = 1'b1;
                ALUOp    = ALUOP_SUM;
            end

            // B-Format (comparación / salto condicional): BEQ, BNE
            7'b1100011: begin
                ALUSrc   = 1'b0;
                Branch   = 1'b1;
                ALUOp    = ALUOP_BRANCH;
            end

            // U-Format: LUI
            7'b0110111: begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                AuipcLui = 2'd1;
                ALUOp    = ALUOP_SUM;
            end

            // U-Format: AUIPC
            7'b0010111: begin
                ALUSrc   = 1'b1;
                RegWrite = 1'b1;
                AuipcLui = 2'd2;
                ALUOp    = ALUOP_SUM;
            end

            // Fase 3: JALR (7'b1100111) y JAL (7'b1101111)
            default: ;
        endcase
    end

endmodule