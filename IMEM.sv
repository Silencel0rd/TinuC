// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: IMEM.sv
//
// Descripcion: Memoria de instrucciones (ROM) de 1024x32 bits con
//              lectura asíncrona e inicialización mediante $readmemh.
// --------------------------------------------------------------------
// Versión: V3.0 | Fecha Modificación: 16/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module IMEM #(
    parameter integer N           = 10,
    parameter integer profundidad = 1024,
    parameter         FICHERO     = "programa_gpio.list"
)(
    input  logic [N-1:0] iaddr,
    output logic [31:0]  idata
);

    logic [31:0] memory [0:profundidad-1];

    initial begin
        $readmemh(FICHERO, memory);
    end

    // Lectura asíncrona por palabra
    assign idata = memory[iaddr];

endmodule