// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: tb_ALU.sv
//
// Descripcion: En este código SystemVerilog se comprueba mediante testbench
//					 la ALU
//
//
// --------------------------------------------------------------------
// Versión: V1.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

`timescale 1ns/1ps 

module tb_ALU(); 
	parameter T=10;
	
	logic CLK; 
	logic [31:0] A; 
    logic [31:0] B; 
    logic [4:0]  ALUControl; 
    logic [31:0] ALUresult; 
    logic        Zero; 
	
	initial
	CLK=0;
	always
	begin
		#(T/2) CLK=~CLK; 
	end 

	
	ALU dut (.A(A), .B(B), .ALUControl(ALUControl), .ALUresult(ALUresult), .Zero(Zero));
 task probar(
        input logic [4:0]  op,
        input logic [31:0] a_prueba, b_prueba, esperado
    );
        ALUControl = op;
        A = a_prueba;
        B = b_prueba;
        #1;

        if (ALUresult !== esperado || Zero !== (esperado == 32'd0))
            $error("Op %0d: result=%h (esperado %h), Zero=%b (esperado %b)",
                   op, ALUresult, esperado, Zero, (esperado == 32'd0));
        else
            $display("Op %0d OK: result=%h, Zero=%b", op, ALUresult, Zero);
    endtask

    initial begin
        probar(5'd0,  32'd5,          32'd3,  32'd8);          // ADD
        probar(5'd1,  32'd8,          32'd3,  32'd5);          // SUB: distintos
        probar(5'd1,  32'd7,          32'd7,  32'd0);          //iguales
        probar(5'd2,  32'd12,         32'd10, 32'd8);          // AND
        probar(5'd3,  32'd12,         32'd10, 32'd14);         // OR
        probar(5'd4,  32'd12,         32'd10, 32'd6);          // XOR
        probar(5'd5,  32'hFFFF_FFFF,  32'd1,  32'd1);          // SLT: -1 < 1
        probar(5'd6,  32'hFFFF_FFFF,  32'd1,  32'd0);          // SLTU: sin signo
        probar(5'd7,  32'd3,          32'd2,  32'd12);         // SLL
        probar(5'd8,  32'h8000_0000,  32'd1,  32'h4000_0000);  // SRL
        probar(5'd9,  32'h8000_0000,  32'd1,  32'hC000_0000);  // SRA
        probar(5'd10, 32'h100,        32'd5,  32'h104);        // JALR

        $finish;
    end
endmodule
