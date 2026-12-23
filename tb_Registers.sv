// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: tb_Registers.sv
//
// Descripcion: En este código SystemVerilog se comprueba mediante testbench
//					 el banco de registros
//
//
// --------------------------------------------------------------------
// Versión: V1.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

`timescale 1ns/1ps

module tb_Registers();
	parameter 	T=10;  
	
	logic 		CLK;  
	logic 		RegWrite;  
	logic [4:0] ReadRegister1;  
	logic [4:0] ReadRegister2;  
	logic [4:0] WriteRegister;  
	logic [31:0] WriteData;
	logic [31:0] ReadData1;
	logic [31:0] ReadData2;
	
Registers Registers
(
	.CLK(CLK) ,
	.RegWrite(RegWrite) ,
	.ReadRegister1(ReadRegister1) ,
	.ReadRegister2(ReadRegister2) ,
	.WriteRegister(WriteRegister) ,
	.WriteData(WriteData) ,
	.ReadData1(ReadData1) ,
	.ReadData2(ReadData2)
);

initial CLK = 1'b0;
always
begin
 #(T/2) CLK = ~CLK;
end

task escribir (input logic [4:0] reg_dest, input logic [31:0] dato);
begin
            @(negedge CLK); // Preparamos las señales en flanco de bajada para cumplir setup
            RegWrite        = 1'b1;
            WriteRegister = reg_dest;
            WriteData       = dato;
            
            @(posedge CLK); // Se ejecuta la escritura en el flanco de subida
            #1;             // Pequeño margen para asegurar que se ha registrado
            RegWrite        = 1'b0; // Desactivamos escritura por seguridad
        end
    endtask
	 
task leer_y_comprobar(
        input logic [4:0]  reg1, input logic [31:0] esperado1,
        input logic [4:0]  reg2, input logic [31:0] esperado2
    );
        begin
            ReadRegister1 = reg1;
            ReadRegister2 = reg2;
            #2; // Esperamos un breve retardo combinacional (no hace falta flanco de reloj)

            if (ReadData1 === esperado1 && ReadData2 === esperado2) 
				begin
                $display("[OK] Tiempo %0t ns | Puerto1(x%0d) = 32'h%08h | Puerto2(x%0d) = 32'h%08h",
                         $time, reg1, ReadData1, reg2, ReadData2);
            end 
				else 
				begin
                $error("[ERROR] Tiempo %0t ns | Esperado: x%0d=32'h%08h, x%0d=32'h%08h | Leido: x%0d=32'h%08h, x%0d=32'h%08h",
                       $time, reg1, esperado1, reg2, esperado2, reg1, ReadData1, reg2, ReadData2);
            end
        end
    endtask

initial begin
        // Inicialización de entradas
        RegWrite       = 1'b0;
        ReadRegister1 = 5'd0;
        ReadRegister2 = 5'd0;
        WriteRegister  = 5'd0;
        WriteData      = 32'd0;

        #8; // Esperamos un poco al inicio

        // Prueba 1: Comprobar que x0 devuelve 0 desde el principio
        leer_y_comprobar(5'd0, 32'd0, 5'd0, 32'd0);

        // Prueba 2: Intentar escribir en x0 (debe ignorarse y seguir valiendo 0)
        escribir(5'd0, 32'hDEADBEEF);
        leer_y_comprobar(5'd0, 32'd0, 5'd0, 32'd0);

        // Prueba 3: Escribir en varios registros (x1, x5 y x31)
        escribir(5'd1,  32'h000000AA);
        escribir(5'd5,  32'h12345678);
        escribir(5'd31, 32'hCAFEBABE);

        // Prueba 4: Leer dos registros distintos a la vez por ambos puertos
        leer_y_comprobar(5'd1, 32'h000000AA, 5'd5,  32'h12345678);
        leer_y_comprobar(5'd5, 32'h12345678, 5'd31, 32'hCAFEBABE);

        // Prueba 5: Sobrescribir un registro existente (x1) y verificar el nuevo valor
        escribir(5'd1, 32'hFFFFFFFF);
        leer_y_comprobar(5'd1, 32'hFFFFFFFF, 5'd0, 32'd0);

        // Prueba 6: Intentar escribir con RegWrite = 0 (no debe modificarse x1)
        @(negedge CLK);
        RegWrite        = 1'b0;
        WriteRegister = 5'd1;
        WriteData       = 32'h00000011;
        @(posedge CLK);
        #1;
        leer_y_comprobar(5'd1, 32'hFFFFFFFF, 5'd31, 32'hCAFEBABE);

        #20;
        $display("FIN");
        $stop;
    end

endmodule











































	 


	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 