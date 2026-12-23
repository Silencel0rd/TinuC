// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: Core_RV32I.sv
//
// Descripcion: Core RV32I segmentado en 5 etapas con interfaz externa
//              adaptada al esquema general de TinuC (Fig. 1).
// --------------------------------------------------------------------
// Versión: V3.0 | Fecha Modificación: 16/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module Core_RV32I #(
    parameter integer N = 10  // 2^10 = 1024 palabras por memoria
)(
    input  logic        CLK,
    input  logic        RESET_N,
    input  logic [31:0] idata,     // Instrucción desde IMEM
    input  logic [31:0] ddata_r,   // Dato leído desde Memory Controller
    output logic [N-1:0] iaddr,    // Dirección de palabra para IMEM
    output logic [N:0]   daddr,    // Dirección de palabra (bit N selecciona GPIO)
    output logic [31:0] ddata_w,   // Dato a escribir
    output logic        d_rw       // 1 = escritura (MemWrite), 0 = lectura
);

    // Señales internas de 32 bits del core segmentado
    logic [31:0] PC_IF;
    logic [31:0] ALUresult_MEM;
    logic [31:0] WriteData_MEM;
    logic        MemRead_MEM;
    logic        MemWrite_MEM;

    // Adaptación de buses de dirección de bytes a dirección de palabras de 32 bits
    assign iaddr   = PC_IF[N+1:2];
    assign daddr   = ALUresult_MEM[N+2:2]; // [12:2]: 0..1023 DMEM, 1024 GPIO
    assign ddata_w = WriteData_MEM;
    assign d_rw    = MemWrite_MEM;

    // 1. Registro IF/ID: pasa PC e instrucción de IF a ID
    logic [31:0] PC_ID, Instruction_ID;

    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N) begin
            PC_ID          <= 32'd0;
            Instruction_ID <= 32'd0;
        end else begin
            PC_ID          <= PC_IF;
            Instruction_ID <= idata;
        end
    end

    // 2. ControlPath en etapa ID (usa Instruction_ID)
    logic       Branch_ID, MemRead_ID, MemToReg_ID, MemWrite_ID, ALUSrc_ID, RegWrite_ID;
    logic [1:0] AuipcLui_ID;
    logic [4:0] signalALUControl_ID;

    ControlPath u_ControlPath (
        .Instruction      (Instruction_ID),
        .Branch           (Branch_ID),
        .MemRead          (MemRead_ID),
        .MemToReg         (MemToReg_ID),
        .MemWrite         (MemWrite_ID),
        .ALUSrc           (ALUSrc_ID),
        .RegWrite         (RegWrite_ID),
        .AuipcLui         (AuipcLui_ID),
        .signalALUControl (signalALUControl_ID)
    );

    // 3. Registros de control ID/EX --> EX/MEM --> MEM/WB
    logic       Branch_EX, MemRead_EX, MemToReg_EX, MemWrite_EX, ALUSrc_EX, RegWrite_EX;
    logic [1:0] AuipcLui_EX;
    logic [4:0] signalALUControl_EX;

    logic       Branch_MEM, MemToReg_MEM, RegWrite_MEM;
    logic       MemToReg_WB, RegWrite_WB;

    // Pasar de ID a EX
    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N) begin
            Branch_EX           <= 1'b0;
            MemRead_EX          <= 1'b0;
            MemToReg_EX         <= 1'b0;
            MemWrite_EX         <= 1'b0;
            ALUSrc_EX           <= 1'b0;
            RegWrite_EX         <= 1'b0;
            AuipcLui_EX         <= 2'd0;
            signalALUControl_EX <= 5'd0;
        end else begin
            Branch_EX           <= Branch_ID;
            MemRead_EX          <= MemRead_ID;
            MemToReg_EX         <= MemToReg_ID;
            MemWrite_EX         <= MemWrite_ID;
            ALUSrc_EX           <= ALUSrc_ID;
            RegWrite_EX         <= RegWrite_ID;
            AuipcLui_EX         <= AuipcLui_ID;
            signalALUControl_EX <= signalALUControl_ID;
        end
    end

    // Pasar de EX a MEM
    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N) begin
            Branch_MEM   <= 1'b0;
            MemRead_MEM  <= 1'b0;
            MemToReg_MEM <= 1'b0;
            MemWrite_MEM <= 1'b0;
            RegWrite_MEM <= 1'b0;
        end else begin
            Branch_MEM   <= Branch_EX;
            MemRead_MEM  <= MemRead_EX;
            MemToReg_MEM <= MemToReg_EX;
            MemWrite_MEM <= MemWrite_EX;
            RegWrite_MEM <= RegWrite_EX;
        end
    end

    // Pasar de MEM a WB
    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N) begin
            MemToReg_WB <= 1'b0;
            RegWrite_WB <= 1'b0;
        end else begin
            MemToReg_WB <= MemToReg_MEM;
            RegWrite_WB <= RegWrite_MEM;
        end
    end

    // 4. DataPath segmentado
    DataPath u_DataPath (
        .CLK            (CLK),
        .RESET_N        (RESET_N),
        .PC_ID          (PC_ID),
        .Instruction_ID (Instruction_ID),
        .ReadData_MEM   (ddata_r),
        // Controles por etapa
        .ALUSrc_EX      (ALUSrc_EX),
        .AuipcLui_EX    (AuipcLui_EX),
        .ALUControl_EX  (signalALUControl_EX),
        .Branch_MEM     (Branch_MEM),
        .MemRead_MEM    (MemRead_MEM),
        .MemWrite_MEM   (MemWrite_MEM),
        .MemToReg_WB    (MemToReg_WB),
        .RegWrite_WB    (RegWrite_WB),
        // Salidas
        .PC_IF          (PC_IF),
        .ALUresult_MEM  (ALUresult_MEM),
        .WriteData_MEM  (WriteData_MEM)
    );

endmodule