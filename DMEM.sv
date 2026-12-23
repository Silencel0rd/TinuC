// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: DMEM.sv
//
// Descripcion: Memoria de datos (RAM) de 1024x32 bits con lectura
//              asíncrona y escritura síncrona habilitada por mem0_ena y mem0_rw.
// --------------------------------------------------------------------
// Versión: V3.0 | Fecha Modificación: 16/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module DMEM #(
    parameter integer N           = 10,
    parameter integer profundidad = 1024,
    parameter         FICHERO     = "datos.list"
)(
    input  logic         CLK,
    input  logic [N-1:0] mem0_addr,
    input  logic [31:0]  mem0_dw,
    input  logic         mem0_ena,
    input  logic         mem0_rw,
    output logic [31:0]  mem0_dr
);

    logic [31:0] memory [0:profundidad-1];

    initial begin
        $readmemh(FICHERO, memory);
    end

    // Lectura asíncrona
    assign mem0_dr = mem0_ena ? memory[mem0_addr] : 32'd0;

    // Escritura síncrona validada por enable y rw
    always_ff @(posedge CLK) begin
        if (mem0_ena && mem0_rw) begin
            memory[mem0_addr] <= mem0_dw;
        end
    end

endmodule