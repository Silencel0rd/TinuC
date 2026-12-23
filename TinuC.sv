// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: TinuC.sv
//
// Descripcion: Módulo Top del microcontrolador TinuC (Fig. 1).
//              Interconecta Core_RV32I, IMEM, DMEM, MemoryController y GPIO.
// --------------------------------------------------------------------
// Versión: V1.0 | Fecha Modificación: 16/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

module TinuC #(
    parameter integer N          = 10,
    parameter         PROG_FILE  = "programa_gpio.list",
    parameter         DATA_FILE  = "datos.list"
)(
    input  logic        CLK,
    input  logic        RESET_N,
    input  logic [15:0] DIN,
    output logic [15:0] DOUT
);

    // Buses entre Core e IMEM
    logic [N-1:0] iaddr;
    logic [31:0]  idata;

    // Buses entre Core y Memory Controller
    logic [N:0]   daddr;
    logic [31:0]  ddata_w;
    logic [31:0]  ddata_r;
    logic         d_rw;

    // Buses entre Memory Controller y DMEM
    logic [N-1:0] mem0_addr;
    logic [31:0]  mem0_dw;
    logic [31:0]  mem0_dr;
    logic         mem0_ena;
    logic         mem0_rw;

    // Buses entre Memory Controller y GPIO
    logic [15:0]  mem1_dout;
    logic [15:0]  mem1_din;
    logic         mem1_ena;

    // 1. Procesador RV32I
    Core_RV32I #(.N(N)) u_core (
        .CLK     (CLK),
        .RESET_N (RESET_N),
        .idata   (idata),
        .ddata_r (ddata_r),
        .iaddr   (iaddr),
        .daddr   (daddr),
        .ddata_w (ddata_w),
        .d_rw    (d_rw)
    );

    // 2. Memoria de Instrucciones (IMEM)
    IMEM #(
        .N       (N),
        .FICHERO (PROG_FILE)
    ) u_imem (
        .iaddr (iaddr),
        .idata (idata)
    );

    // 3. Controlador de Memoria (MEM_CTRL)
    MemoryController #(.N(N)) u_mem_ctrl (
        .daddr     (daddr),
        .ddata_w   (ddata_w),
        .d_rw      (d_rw),
        .ddata_r   (ddata_r),
        .mem0_addr (mem0_addr),
        .mem0_dw   (mem0_dw),
        .mem0_dr   (mem0_dr),
        .mem0_ena  (mem0_ena),
        .mem0_rw   (mem0_rw),
        .mem1_dout (mem1_dout),
        .mem1_din  (mem1_din),
        .mem1_ena  (mem1_ena)
    );

    // 4. Memoria de Datos (DMEM)
    DMEM #(
        .N       (N),
        .FICHERO (DATA_FILE)
    ) u_dmem (
        .CLK       (CLK),
        .mem0_addr (mem0_addr),
        .mem0_dw   (mem0_dw),
        .mem0_ena  (mem0_ena),
        .mem0_rw   (mem0_rw),
        .mem0_dr   (mem0_dr)
    );

    // 5. Módulo de E/S de Propósito General (GPIO)
    GPIO u_gpio (
        .CLK       (CLK),
        .RESET_N   (RESET_N),
        .mem1_dout (mem1_dout),
        .mem1_ena  (mem1_ena),
        .mem1_din  (mem1_din),
        .DIN       (DIN),
        .DOUT      (DOUT)
    );
    //assign DOUT = DIN;
endmodule