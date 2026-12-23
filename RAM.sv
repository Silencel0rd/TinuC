// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: RAM.sv
//
// Descripcion: En este código SystemVerilog se va a programar una memoria
//  				 RAM, para ello vamos a usar registros, además nos especifican
//					 que usemos las funciones $readmemh o $readmemb
//
// Para realizar este código nos hemos basado en la web proporcionada:
// https://www.asic-world.com/verilog/memory_fsm1.html
// --------------------------------------------------------------------
// Versión: V1.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module RAM (CLK, direccion, data_out, data_in, MemWrite);
	parameter ancho = 32;
	parameter profundidad = 1024;
	localparam ADDR_WIDTH = $clog2(profundidad);
	parameter FICHERO =  "datos.list";
	parameter FICHERO1 =  "datos(2).list";
	parameter FICHERO2 =  "datos(3).list";
	
	input logic CLK;
	input logic [ancho-1:0] direccion;
	input logic MemWrite; //MemWrite=1 habilita la escritura
	input logic [ancho-1:0] data_in; //Son los datos que queremos escribir
	output logic [ancho-1:0] data_out; //Son los datos que leemos

	logic [ancho-1:0] memory[0:profundidad-1]; //Ancho [31:0] de 32 bits, Profundidad de tamaño [0:1023]: 1024 posiciones
	//Básicamente tenemos 1024 direcciones/posiciones de 32 bits cada una.
	
	initial begin
		$readmemh(FICHERO, memory); //El memory.list es el archivo con nuestro programa en ensamblador en hexadecimal
		//Usamos $readmemh porque queremos leer hexadecimal, $readmemb sólo lee en binario
	end
	
	//Como especifica el enunciado: 
	//a memoria RAM deberá implementar lecturas asíncronas y escrituras síncronas (validadas mediante una señal de habilitación de escritura, MemWrite)
	//Aquí habrá que hacer un always para que la lectura sea síncrona y un if para decidir si la RAM hace la lectura
	
	//LECTURA ASÍNCRONA
	assign data_out = memory[direccion[ADDR_WIDTH+1:2]]; 
	
	//ESCRITURA SÍNCRONO
	always_ff @(posedge CLK) begin
        if (MemWrite) begin
            memory[direccion[ADDR_WIDTH+1:2]] <= data_in;
        end
    end
	
endmodule
