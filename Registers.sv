// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: Registers.sv
//
// Descripcion: En este código SystemVerilog se va a programar el banco
//					 de registros
//
// --------------------------------------------------------------------
// Versión: V2.0 | Fecha Modificación: 08/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module Registers (CLK, RegWrite, ReadRegister1, ReadRegister2, WriteRegister, WriteData, ReadData1, ReadData2);

    input  logic        CLK;
    input  logic        RegWrite; //Señal que viene de Control para poder escribir
    input  logic [4:0]  ReadRegister1; //Número del primer registro a leer
    input  logic [4:0]  ReadRegister2; //Número del segundo registro aleer
    input  logic [4:0]  WriteRegister; //numero de registro donde quiero escribir
    input  logic [31:0] WriteData; //Valor a escribir 
    output logic [31:0] ReadData1; //Valor que se lee en el primer puerto
    output logic [31:0] ReadData2; //Valor que se lee en el segundo puerto


    // Cada posición de este array guarda un registro de 32 bits.
    logic [31:0] registros [0:31];

	 initial begin
		  for (int i = 0; i < 32; i++) 
		  begin
		 	  registros[i] = 32'd0;
		  end
	 end

    // Dos lecturas asíncronas. Leer x0 siempre devuelve cero.
    assign ReadData1 = (ReadRegister1 == 5'd0) ? 32'd0 : registros[ReadRegister1];
    assign ReadData2 = (ReadRegister2 == 5'd0) ? 32'd0 : registros[ReadRegister2];

    always @(posedge CLK) begin
        if (RegWrite && (WriteRegister != 5'd0)) 
		  begin
            registros[WriteRegister] <= WriteData;
        end
    end

endmodule