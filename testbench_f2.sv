// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: testbench_f2.sv
// --------------------------------------------------------------------

`timescale 100ns/1ps
module testbench_f2();
    localparam T = 10;
    localparam MAX_CICLOS = 5000;

    logic        CLK, RESET_N;
    logic [31:0] Instruction_IF;
    logic [31:0] ReadData_MEM;
    logic [31:0] PC_IF;
    logic [31:0] ALUresult_MEM;
    logic [31:0] WriteData_MEM;
    logic        MemRead_MEM;
    logic        MemWrite_MEM;

    ROM ROM_inst (
        .direccion   (PC_IF),
        .instruccion (Instruction_IF)
    );
    defparam ROM_inst.ancho       = 32;
    defparam ROM_inst.profundidad = 1024;
    defparam ROM_inst.FICHERO     = "programa.list";

    RAM RAM_inst (
        .CLK       (CLK),
        .direccion (ALUresult_MEM),
        .data_out  (ReadData_MEM),
        .data_in   (WriteData_MEM),
        .MemWrite  (MemWrite_MEM)
    );
    defparam RAM_inst.ancho       = 32;
    defparam RAM_inst.profundidad = 1024;
    defparam RAM_inst.FICHERO     = "datos.list";

    Core_RV32I duv (
        .CLK            (CLK),
        .RESET_N        (RESET_N),
        .Instruction_IF (Instruction_IF),
        .ReadData_MEM   (ReadData_MEM),
        .PC_IF          (PC_IF),
        .ALUresult_MEM  (ALUresult_MEM),
        .WriteData_MEM  (WriteData_MEM),
        .MemRead_MEM    (MemRead_MEM),
        .MemWrite_MEM   (MemWrite_MEM)
    );

    initial CLK = 0;
    always #(T/2) CLK = ~CLK;

    task comprobar_fibonacci;
        int n;
        logic [31:0] a, b, sig;
        int errores;
        begin
            errores = 0;
            n = RAM_inst.memory[0];
            a = 32'd0;
            b = 32'd1;
            $display("=== Comprobando Fibonacci (N=%0d) ===", n);
            for (int i = 1; i <= n; i++) begin
                $display("RAM[%0d] = %0d (32'h%08h) | esperado = %0d",
                         i, RAM_inst.memory[i], RAM_inst.memory[i], a);
                if (RAM_inst.memory[i] !== a)
                    errores++;
                sig = a + b;
                a   = b;
                b   = sig;
            end
            $display("Total errores Fibonacci: %0d", errores);
        end
    endtask

    initial begin
        RESET_N = 0;
        #(T*2) RESET_N = 1;

        fork
            begin
                wait (Instruction_IF == 32'h00000063);
                $display("Fin del programa detectado en IF en t=%0t", $time);
                #(T*15);
            end
            begin
                repeat (MAX_CICLOS) @(posedge CLK);
                $fatal(1, "ERROR: Superado el limite de ciclos");
            end
        join_any

        disable fork;
        #1;
        comprobar_fibonacci();
        $stop;
    end

endmodule