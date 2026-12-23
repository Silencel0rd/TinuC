// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: GPIO.sv
//
// Descripcion: Módulo de Entrada/Salida de propósito general (16 in / 16 out)
//              mapeado en memoria para el microcontrolador TinuC.
// --------------------------------------------------------------------
// Versión: V1.0 | Fecha Modificación: 16/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module GPIO (
    input  logic        CLK,
    input  logic        RESET_N,
    input  logic [15:0] mem1_dout,  // Dato procedente del Memory Controller
    input  logic        mem1_ena,   // Habilitación de escritura en registro de salida
    output logic [15:0] mem1_din,   // Dato hacia el Memory Controller
    input  logic [15:0] DIN,        // Pines físicos de entrada (ej. Switches DE2-115)
    output logic [15:0] DOUT        // Pines físicos de salida (ej. LEDs DE2-115)
);

    // Registro de salida: actualiza DOUT cuando el procesador escribe en GPIO
    always_ff @(posedge CLK or negedge RESET_N) begin
        if (!RESET_N) begin
            DOUT <= 16'd0;
        end else if (mem1_ena) begin
            DOUT <= mem1_dout;
        end
    end

    // Lectura de los pines de entrada externos
    assign mem1_din = DIN;

endmodule