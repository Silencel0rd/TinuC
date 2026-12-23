// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: tb_ROM_basic.sv
//
// Descripcion: En este código SystemVerilog se comprueba mediante testbench
//					 la memoria ROM
//
//
// --------------------------------------------------------------------
// Versión: V1.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

`timescale 1ns/100ps

module tb_ROM_basic();
		parameter ancho = 32;
		parameter profundidad = 1024;
	
		logic [ancho-1:0] direccion;
		logic [ancho-1:0] instruccion;
 
		ROM #(.ancho(ancho), .profundidad(profundidad)) rom
		( 
			.direccion(direccion) ,
			.instruccion(instruccion)
		);

		
		/*
		task prueba;
			input logic [ancho-1:0] dir;
			begin
				direccion = dir;

			end
		endtask
		*/
		
		//Este tb unicamente almacenaba la instrucción de la dirección que indicaba
		/*
		initial begin
			prueba(32'd0);
			#10;
			prueba(32'd1);
			#10;
			prueba(32'h0000000A);
			$stop;
		end
		*/
		
		initial begin
		// Recorre todas las posiciones desde 0 hasta el límite de la memoria
		for (int i = 0; i < profundidad; i++) begin //Se avanza 1 posición por iteración, como mucho llegaremos a tantas direcciones como el valor de profundidad
			direccion = i*4; //Se está trabajando con la dirección i 
			#1; // Pequeño retardo de 1 para que la lectura combinacional se estabilice

			// Si la instrucción es X (indefinida), significa que se acabaron los datos(instrucciones) del .list
			if ($isunknown(instruccion)) begin
				$display("Fin de las instrucciones en la posicion %0d", i);
				break; // Sale del bucle automáticamente si detecta que es indefinida
			end

			$display("Direccion %0d -> Instruccion: %h", i, instruccion);
			#1; // Pequeño retardo de 1 para que la lectura combinacional se estabilice
		end
		
		$stop;
	end
		
endmodule
