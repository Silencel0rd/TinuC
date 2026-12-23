// --------------------------------------------------------------------
// Universitat Politecnica de Valencia
// Escuela Tecnica Superior de Ingenieros de Telecomunicacion
// --------------------------------------------------------------------
// Integracion de Sistemas Digitales
// Curso 2026 - 2027
// --------------------------------------------------------------------
// Nombre del archivo: ControlPath.sv
//
// Descripcion: En este código SystemVerilog se va a programar
//				    tanto la unidad de Control como el ALUControl para que se
// 				 generen las señales de control necesarias.
//
// --------------------------------------------------------------------
// Versión: V2.0 | Fecha Modificación: 12/12/2026
//
// Autores: Grupo A1-EQUIPO 2
// --------------------------------------------------------------------

//Este módulo es completamente combinacional, por lo que no depende ni de CLK ni RSTn
module ControlPath (Instruction, Branch, MemRead, MemToReg, MemWrite, ALUSrc, RegWrite, AuipcLui, signalALUControl);

		input logic [31:0]Instruction;
		//Control 
		logic [6:0]opcode; //Corresponde a los bits [6:0] de Instruccion
		assign opcode = Instruction[6:0];
		
		output logic Branch;
		output logic MemRead;
		output logic MemToReg;
		logic [1:0]ALUOp;
		output logic MemWrite;
		output logic ALUSrc;
		output logic RegWrite;
		output logic [1:0]AuipcLui;
		
		//ALUControl
		
		//Como input recibe ALUOp
		logic [3:0] func_bus;
		assign func_bus = {Instruction[30], Instruction[14:12]}; //{funct7[5], funct3}
		
		output logic [4:0]signalALUControl;
		
		//CONTROL
		Control Control
		(
			.opcode(opcode) ,
			.Branch(Branch) ,
			.MemRead(MemRead) ,
			.MemToReg(MemToReg) ,
			.ALUOp(ALUOp) ,
			.MemWrite(MemWrite) ,
			.ALUSrc(ALUSrc) ,
			.RegWrite(RegWrite) ,
			.AuipcLui(AuipcLui)
		);

		//ALU_CONTROL
		ALUControl ALUControl
		(
			.ALUOp(ALUOp) ,
			.func_bus(func_bus) ,
			.signalALUControl(signalALUControl)
		);

endmodule






