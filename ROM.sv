// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: ROM.sv
//
// Descripcion: En este código SystemVerilog se va a programar una memoria
//  				 ROM, para ello vamos a usar registros, además nos especifican
//					 que usemos las funciones $readmemh o $readmemb
//
// Para realizar este código nos hemos basado en la web proporcionada:
// https://www.asic-world.com/verilog/memory_fsm1.html
// --------------------------------------------------------------------
// Versión: V2.0 | Fecha Modificación: 18/11/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module ROM (direccion, instruccion);
	
	parameter ancho = 32;
	parameter profundidad = 1024;
	localparam ADDR_WIDTH = $clog2(profundidad);
	parameter FICHERO = "programa.list";
	parameter FICHERO1 = "programa(1).list";
	parameter FICHERO2 = "programa(2).list";
	
	input logic [ancho-1:0] direccion;
	output logic [ancho-1:0] instruccion;

	logic [ancho-1:0] memory[0:profundidad-1]; //Ancho [31:0] de 32 bits, Profundidad de tamaño [0:1023]: 1024 posiciones
	//Básicamente tenemos 1024 direcciones/posiciones de 32 bits cada una.
	
	initial begin
		$readmemh(FICHERO, memory); //El memory.list es el archivo con nuestro programa en ensamblador en hexadecimal
		//Usamos $readmemh porque queremos leer hexadecimal, $readmemb sólo lee en binario
	end
	
	//Como especifica el enunciado: LA MEMORIA ROM DEBERÁ IMPLEMENTAR LECTURAS ASÍNCRONAS
	assign instruccion = memory[direccion[ADDR_WIDTH+1:2]]; //Para hacer lectura asíncrona
	
endmodule
