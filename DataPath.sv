// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: DataPath.sv
//
// Descripcion: DataPath segmentado en 5 etapas (IF, ID, EX, MEM, WB)
//              partiendo del diseño monociclo.
// --------------------------------------------------------------------

module DataPath (
    input  logic        CLK,
    input  logic        RESET_N,
    input  logic [31:0] PC_ID,
    input  logic [31:0] Instruction_ID,
    input  logic [31:0] ReadData_MEM,
    // Controles por etapa
    input  logic        ALUSrc_EX,
    input  logic [1:0]  AuipcLui_EX,
    input  logic [4:0]  ALUControl_EX,
    input  logic        Branch_MEM,
    input  logic        MemRead_MEM,
    input  logic        MemWrite_MEM,
    input  logic        MemToReg_WB,
    input  logic        RegWrite_WB,
    // Salidas
    output logic [31:0] PC_IF,
    output logic [31:0] ALUresult_MEM,
    output logic [31:0] WriteData_MEM
);
    // ETAPA IF: PC y PC + 4
    logic [31:0] PC_Next;
    logic [31:0] PC_Plus_4;
    logic [31:0] PC_Branch_MEM;
    logic        Branch_Taken_MEM;

    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N)
            PC_IF <= 32'd0;
        else
            PC_IF <= PC_Next;
    end

    ALU Add_PC_4 (
        .A          (PC_IF),
        .B          (32'd4),
        .ALUControl (5'd0),
        .ALUresult  (PC_Plus_4),
        .Zero       ()
    );

    assign PC_Next = Branch_Taken_MEM ? PC_Branch_MEM : PC_Plus_4;

    // ETAPA ID: Decodificación de campos, Inmediato y Banco de Registros
    logic [4:0]  Read_register_1;
    logic [4:0]  Read_register_2;
    logic [4:0]  Write_register_ID;
    logic [2:0]  Funct3_ID;
    logic [31:0] Imm_Gen_Out_ID;
    logic [31:0] Read_data_1_ID;
    logic [31:0] Read_data_2_ID;

    // Señales de retorno desde WB
    logic [4:0]  Write_register_WB;
    logic [31:0] Write_data_reg_WB;

    assign Read_register_1  = Instruction_ID[19:15];
    assign Read_register_2  = Instruction_ID[24:20];
    assign Write_register_ID = Instruction_ID[11:7];
    assign Funct3_ID        = Instruction_ID[14:12];

    ImmGen Imm_Gen (
        .instr   (Instruction_ID),
        .imm_out (Imm_Gen_Out_ID)
    );

    Registers u_registers (
        .CLK           (CLK),
        .RegWrite      (RegWrite_WB),
        .ReadRegister1 (Read_register_1),
        .ReadRegister2 (Read_register_2),
        .WriteRegister (Write_register_WB),
        .WriteData     (Write_data_reg_WB),
        .ReadData1     (Read_data_1_ID),
        .ReadData2     (Read_data_2_ID)
    );

    // REGISTRO ID/EX
    logic [31:0] PC_EX;
    logic [31:0] Read_data_1_EX;
    logic [31:0] Read_data_2_EX;
    logic [31:0] Imm_Gen_Out_EX;
    logic [4:0]  Write_register_EX;
    logic [2:0]  Funct3_EX;

    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N) begin
            PC_EX             <= 32'd0;
            Read_data_1_EX    <= 32'd0;
            Read_data_2_EX    <= 32'd0;
            Imm_Gen_Out_EX    <= 32'd0;
            Write_register_EX <= 5'd0;
            Funct3_EX         <= 3'd0;
        end else begin
            PC_EX             <= PC_ID;
            Read_data_1_EX    <= Read_data_1_ID;
            Read_data_2_EX    <= Read_data_2_ID;
            Imm_Gen_Out_EX    <= Imm_Gen_Out_ID;
            Write_register_EX <= Write_register_ID;
            Funct3_EX         <= Funct3_ID;
        end
    end

    // ETAPA EX: Cálculo de dirección de salto y ALU principal
    logic [31:0] PC_Branch_EX;
    logic [31:0] Mux_AuipcLui_Out;
    logic [31:0] Mux_ALUSrc_Out;
    logic [31:0] ALU_result_EX;
    logic        Zero_EX;

    ALU Add_PC_Imm (
        .A          (PC_EX),
        .B          (Imm_Gen_Out_EX),
        .ALUControl (5'd0),
        .ALUresult  (PC_Branch_EX),
        .Zero       ()
    );

    always_comb begin
        case (AuipcLui_EX)
            2'd0:    Mux_AuipcLui_Out = Read_data_1_EX;
            2'd1:    Mux_AuipcLui_Out = 32'd0;
            2'd2:    Mux_AuipcLui_Out = PC_EX;
            default: Mux_AuipcLui_Out = Read_data_1_EX;
        endcase
    end

    assign Mux_ALUSrc_Out = ALUSrc_EX ? Imm_Gen_Out_EX : Read_data_2_EX;

    ALU Main_ALU (
        .A          (Mux_AuipcLui_Out),
        .B          (Mux_ALUSrc_Out),
        .ALUControl (ALUControl_EX),
        .ALUresult  (ALU_result_EX),
        .Zero       (Zero_EX)
    );

    // REGISTRO EX/MEM y ETAPA MEM
    logic        Zero_MEM;
    logic [4:0]  Write_register_MEM;
    logic [2:0]  Funct3_MEM;

    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N) begin
            PC_Branch_MEM    <= 32'd0;
            Zero_MEM         <= 1'b0;
            ALUresult_MEM    <= 32'd0;
            WriteData_MEM    <= 32'd0;
            Write_register_MEM <= 5'd0;
            Funct3_MEM       <= 3'd0;
        end else begin
            PC_Branch_MEM    <= PC_Branch_EX;
            Zero_MEM         <= Zero_EX;
            ALUresult_MEM    <= ALU_result_EX;
            WriteData_MEM    <= Read_data_2_EX;
            Write_register_MEM <= Write_register_EX;
            Funct3_MEM       <= Funct3_EX;
        end
    end

    always_comb begin
        Branch_Taken_MEM = 1'b0;
        if (Branch_MEM) begin
            if (Funct3_MEM == 3'b000 && Zero_MEM)        // BEQ
                Branch_Taken_MEM = 1'b1;
            else if (Funct3_MEM == 3'b001 && !Zero_MEM) // BNE
                Branch_Taken_MEM = 1'b1;
        end
    end

    // REGISTRO MEM/WB y ETAPA WB
    logic [31:0] ReadData_MEM_WB;
    logic [31:0] ALU_result_WB;

    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N) begin
            ReadData_MEM_WB   <= 32'd0;
            ALU_result_WB     <= 32'd0;
            Write_register_WB <= 5'd0;
        end else begin
            ReadData_MEM_WB   <= ReadData_MEM;
            ALU_result_WB     <= ALUresult_MEM;
            Write_register_WB <= Write_register_MEM;
        end
    end

    assign Write_data_reg_WB = MemToReg_WB ? ReadData_MEM_WB : ALU_result_WB;

endmodule