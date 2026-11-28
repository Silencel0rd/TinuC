// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: tb_RAM_basic.sv
//
// Descripcion: En este código SystemVerilog se comprueba mediante testbench
//              la memoria RAM
// --------------------------------------------------------------------
// Versión: V2.0 | Fecha Modificación: 25/11/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

`timescale 1ns/100ps

module tb_RAM_basic();
	parameter ancho = 32;
	parameter profundidad = 1024;
	localparam T = 20; // Periodo de reloj de 20 ns

	logic CLK = 0;
	logic [ancho-1:0] direccion;
	logic [ancho-1:0] data_in;
	logic [ancho-1:0] data_out;
	logic MemWrite;

	RAM #(.ancho(ancho), .profundidad(profundidad)) ram ( 
		.CLK(CLK),
		.direccion(direccion),
		.data_in(data_in),
		.data_out(data_out),
		.MemWrite(MemWrite)
	);

	always #(T/2) CLK = ~CLK;
	
	task prueba(
		input logic [ancho-1:0] dir,
		input logic [ancho-1:0] dato_escribir
	);
		begin
			// 1. Lectura asíncrona del valor previo en esa dirección
			@(negedge CLK);
			direccion = dir;
			MemWrite  = 0;
			#2;

			// 2. Preparar dirección, dato y habilitación juntos en flanco de bajada
			@(negedge CLK);
			direccion = dir;
			data_in   = dato_escribir;
			MemWrite  = 1;

			// 3. Esperar al flanco de subida donde la RAM guarda el dato y desactivar escritura
			@(posedge CLK);
			#2;
			MemWrite = 0;
		end
	endtask
	
	initial begin
		// Inicialización con todo a 0
		direccion = {ancho{1'b0}};
		data_in   = {ancho{1'b0}};
		MemWrite  = 0;

		prueba(32'd0, 32'h00007777);
		#10;
		prueba(32'd1, 32'h0000AAAA);
		#10;
		prueba(32'h0000000A, 32'h0000BBBB);
		#10;

		// Comprobación final leyendo la posición 0 de nuevo
		direccion = 32'd0;
		#10;
		$stop;
	end
		
endmodule