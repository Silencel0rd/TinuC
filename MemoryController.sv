// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: MemoryController.sv
//
// Descripcion: Controlador de memoria interno (MEM_CTRL).
//              Enruta accesos entre DMEM (0..1023) y GPIO (1024 / 0x1000).
// --------------------------------------------------------------------
// Versión: V1.0 | Fecha Modificación: 16/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module MemoryController #(
    parameter integer N = 10
)(
    // Interfaz con RVI32 Core
    input  logic [N:0]    daddr,       // Dirección de palabra (bit N selecciona periférico)
    input  logic [31:0]   ddata_w,     // Dato a escribir desde el core
    input  logic          d_rw,        // 1 = escritura, 0 = lectura
    output logic [31:0]   ddata_r,     // Dato leído hacia el core

    // Interfaz con DMEM (mem0)
    output logic [N-1:0]  mem0_addr,   // Dirección de palabra para DMEM
    output logic [31:0]   mem0_dw,     // Dato a escribir en DMEM
    input  logic [31:0]   mem0_dr,     // Dato leído de DMEM
    output logic          mem0_ena,    // Habilitación de DMEM
    output logic          mem0_rw,     // Habilitación de escritura en DMEM

    // Interfaz con GPIO (mem1)
    output logic [15:0]   mem1_dout,   // Dato de 16 bits hacia GPIO (salida)
    input  logic [15:0]   mem1_din,    // Dato de 16 bits desde GPIO (entrada)
    output logic          mem1_ena     // Habilitación de escritura en GPIO
);

    logic sel_gpio;
    assign sel_gpio = daddr[N]; // 0 -> DMEM (0x0000..0x0FFC), 1 -> GPIO (0x1000)

    // Conexiones hacia DMEM
    assign mem0_addr = daddr[N-1:0];
    assign mem0_dw   = ddata_w;
    assign mem0_ena  = ~sel_gpio;
    assign mem0_rw   = (~sel_gpio) & d_rw;

    // Conexiones hacia GPIO
    assign mem1_dout = ddata_w[15:0];
    assign mem1_ena  = sel_gpio & d_rw;

    // Multiplexor de lectura hacia el Core (extiende a 32 bits los 16 bits del GPIO)
    assign ddata_r   = sel_gpio ? {16'd0, mem1_din} : mem0_dr;

endmodule