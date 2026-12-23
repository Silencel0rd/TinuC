`timescale 1ns/1ps

module tb_TinuC();
    localparam int T = 20;
    localparam int N = 10;

    logic        CLK = 1'b0;
    logic        RESET_N;
    logic [15:0] DIN;
    logic [15:0] DOUT;

    always #(T/2) CLK = ~CLK;

    TinuC #(
        .N         (N),
        .PROG_FILE ("programa_gpio.list"),
        .DATA_FILE ("datos.list")
    ) dut (
        .CLK     (CLK),
        .RESET_N (RESET_N),
        .DIN     (DIN),
        .DOUT    (DOUT)
    );

    initial begin
        RESET_N = 1'b0;
        DIN     = 16'h0000;

        repeat (2) @(posedge CLK);
        RESET_N = 1'b1;

        // Prueba 1: enviar patrón 16'hA55A por DIN
        @(negedge CLK);
        DIN = 16'hA55A;
        repeat (6) @(posedge CLK);
        $display("[t=%0t] DIN=%h -> DOUT=%h", $time, DIN, DOUT);

        // Prueba 2: cambiar DIN a 16'h00FF y comprobar actualización de DOUT
        @(negedge CLK);
        DIN = 16'h00FF;
        repeat (6) @(posedge CLK);
        $display("[t=%0t] DIN=%h -> DOUT=%h", $time, DIN, DOUT);

        $stop;
    end

endmodule