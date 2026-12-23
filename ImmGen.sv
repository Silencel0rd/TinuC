// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: ImmGen.sv
//
// Descripcion: En este código SystemVerilog se va a programar
//				    el Generador de Inmediatos
//
// --------------------------------------------------------------------
// Versión: V2.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module ImmGen (
    input  logic [31:0] instr,
    output logic [31:0] imm_out
);

    logic [6:0]  opcode;
    logic [31:0] imm_i, imm_s, imm_b, imm_u, imm_j;

    assign opcode = instr[6:0];

    // Reconstrucción de inmediatos estándar RV32I (extendidos a 32 bits)
    assign imm_i = {{20{instr[31]}}, instr[31:20]};
    assign imm_s = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    assign imm_b = {{19{instr[31]}}, instr[31], instr[7],
                    instr[30:25], instr[11:8], 1'b0};
    assign imm_u = {instr[31:12], 12'b0};
    assign imm_j = {{11{instr[31]}}, instr[31], instr[19:12],
                    instr[20], instr[30:21], 1'b0};

    always_comb begin
        case (opcode)
            // I-Format: ADDI, SLTI, SLTIU, XORI, ORI, ANDI, SLLI, SRLI, SRAI, LW, JALR
            7'b0010011,
            7'b0000011,
            7'b1100111: imm_out = imm_i;

            // S-Format: SW (y SB/SH si se amplían)
            7'b0100011: imm_out = imm_s;

            // B-Format: BEQ, BNE, BLT, BGE, BLTU, BGEU
            7'b1100011: imm_out = imm_b;

            // U-Format: LUI y AUIPC
            7'b0110111,
            7'b0010111: imm_out = imm_u;

            // J-Format: JAL
            7'b1101111: imm_out = imm_j;

            // R-Format (7'b0110011) u otros: no usan inmediato
            default:    imm_out = 32'd0;
        endcase
    end

endmodule