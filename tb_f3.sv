// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: tb_f3.sv
//
// Descripcion: Verificación final de la fase 3
//
// --------------------------------------------------------------------
// Versión: V2.1 | Fecha Modificación: 15/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

`timescale 1ns/1ps

module tb_f3;

  localparam int T          = 10;
  localparam int MAX_CICLOS = 2000;

  logic        CLK = 0;
  logic        RESET_N = 0;
  logic [31:0] Instruction_IF;
  logic [31:0] ReadData_MEM;
  logic [31:0] PC_IF;
  logic [31:0] ALUresult_MEM;
  logic [31:0] WriteData_MEM;
  logic        MemRead_MEM;
  logic        MemWrite_MEM;
  logic [31:0]  instr_muestreada;

  always #(T/2) CLK = ~CLK;
 

  // --- Covergroup muestreado explícitamente en cada ciclo activo ---
  covergroup cg_instrucciones_f3;
  option.per_instance = 1;
  option.name = "cg_instrucciones_f3";

  // 1. Opcodes principales de RV32I
  cp_opcode: coverpoint instr_muestreada[6:0] {
    bins load_lw   = {7'b0000011}; // lw / cargas
    bins store_sw  = {7'b0100011}; // sw / almacenes
    bins branch    = {7'b1100011}; // beq, bne, blt, bge...
    bins jal       = {7'b1101111};
    bins jalr      = {7'b1100111};
    bins op_imm    = {7'b0010011}; // addi, slti, xori, ori, andi, slli, srli/srai
    bins op_reg    = {7'b0110011}; // add, sub, sll, slt, xor, srl/sra, or, and
    bins lui       = {7'b0110111};
    bins auipc     = {7'b0010111};
    // Si añades una instrucción nueva en Fase 3.1 / 3.2 con otro opcode, añade aquí su bin:
    // bins nueva_inst = {7'b...};
  }

  // 2. Instrucciones clave en Fase 3 (NOP para riesgos y salto de fin)
  cp_claves_fase3: coverpoint instr_muestreada {
    bins nop_addi_x0 = {32'h00000013}; // NOP (addi x0, x0, 0)
    bins fin_beq_x0  = {32'h00000063}; // Fin de programa (beq x0, x0, fin)
  }

  // 3. Operaciones aritmético-lógicas concretas (funct3 + funct7 en R-type)
  cp_r_type_func: coverpoint {instr_muestreada[30], instr_muestreada[14:12]} iff (instr_muestreada[6:0] == 7'b0110011) {
    bins add_op  = {4'b0_000};
    bins sub_op  = {4'b1_000};
    bins sll_op  = {4'b0_001};
    bins slt_op  = {4'b0_010};
    bins xor_op  = {4'b0_100};
    bins srl_op  = {4'b0_101};
    bins sra_op  = {4'b1_101};
    bins or_op   = {4'b0_110};
    bins and_op  = {4'b0_111};
  }

  // 4. Saltos condicionales por funct3
  cp_branches: coverpoint instr_muestreada[14:12] iff (instr_muestreada[6:0] == 7'b1100011) {
    bins beq_b = {3'b000};
    bins bne_b = {3'b001};
    bins blt_b = {3'b100};
    bins bge_b = {3'b101};
  }
endgroup

cg_instrucciones_f3 cov_f3 = new();


	always_comb begin
	  // Si en tu Core_RV32I existe Instruction_ID, puedes cambiar Instruction_IF por dut.Instruction_ID
	  instr_muestreada = Instruction_IF;
	end

	always @(posedge CLK) begin
	  if (RESET_N && !$isunknown(instr_muestreada)) begin
		 cov_f3.sample();
	  end
	end

  // --- Procesador segmentado de Fase 3 ---
  Core_RV32I dut (
    .CLK            (CLK),
    .RESET_N        (RESET_N),
    .Instruction_IF (Instruction_IF),
    .ReadData_MEM   (ReadData_MEM),
    .PC_IF          (PC_IF),
    .ALUresult_MEM  (ALUresult_MEM),
    .WriteData_MEM  (WriteData_MEM),
    .MemRead_MEM    (MemRead_MEM),
    .MemWrite_MEM   (MemWrite_MEM)
  );

  
	 ROM rom_mem (
	  .direccion   (PC_IF),
	  .instruccion (Instruction_IF)
	);

	RAM ram_mem (
	  .CLK       (CLK),
	  .direccion (ALUresult_MEM),
	  .data_out  (ReadData_MEM),
	  .data_in   (WriteData_MEM),
	  .MemWrite  (MemWrite_MEM)
	);
 

  // Muestreo del covergroup y comprobación básica en cada flanco de reloj
  always @(posedge CLK) begin
    if (RESET_N && !$isunknown(Instruction_IF)) begin
      cov_f3.sample();
    end
  end

  // --- Tarea para cargar un juego de archivos y ejecutarlo ---
  task automatic correr_caso(input string f_prog, input string f_datos);
    int ciclos;
    bit fin_visto;
    begin
      RESET_N   = 0;
      ciclos    = 0;
      fin_visto = 0;

      rom_mem.memory = '{default: '0};
      ram_mem.memory = '{default: '0};

      $readmemh(f_prog,  rom_mem.memory);
      $readmemh(f_datos, ram_mem.memory);

      #(T*2);
      @(negedge CLK);
      RESET_N = 1;

      // Comprueba que tras soltar reset el PC arranque en 0
      @(posedge CLK);
      assert (PC_IF === 32'h00000000)
        else $warning("[%s] PC inicial inesperado: %h", f_prog, PC_IF);

      while (ciclos < MAX_CICLOS && !fin_visto) begin
        @(posedge CLK);
        ciclos++;
        if (Instruction_IF == 32'h00000063) begin
          fin_visto = 1;
          $display("[%0t ns] '%s' alcanzó instrucción de fin (32'h00000063) en %0d ciclos.",
                   $time, f_prog, ciclos);
        end
      end

      if (!fin_visto) begin
        $fatal(1, "ERROR: '%s' no llegó a 32'h00000063 antes de %0d ciclos.", f_prog, MAX_CICLOS);
      end

      // Margen de ciclos para que las últimas etapas (ID/EX/MEM/WB) terminen
      repeat (15) @(posedge CLK);
    end
  endtask

  initial begin
    correr_caso("programa.list",    "datos.list");
    correr_caso("programa(1).list", "datos(2).list");
    correr_caso("programa(2).list", "datos(3).list");

    $stop;
  end

endmodule

   
 







