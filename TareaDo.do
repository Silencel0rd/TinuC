

# 1. Compilar los archivos del diseño del hardware
vlog -sv ROM.sv RAM.sv ALU.sv Registers.sv ControlPath.sv Control.sv ALUControl.sv DataPath.sv ImmGen.sv Core_RV32I_versionF1yF2.sv

# 2. Compilar el testbench
vlog -sv testbench_f2.sv

# 3. Iniciar la simulación con optimizaciones de visibilidad habilitadas
vsim -voptargs="+acc" work.testbench_f2


#Agrupar las señales de interés
add wave -noupdate -expand -group IF /testbench_f2/Instruction_IF
add wave -noupdate -expand -group IF /testbench_f2/PC_IF
add wave -noupdate -expand -group ID /testbench_f2/duv/PC_ID
add wave -noupdate -expand -group ID /testbench_f2/duv/Instruction_ID
add wave -noupdate -expand -group ID /testbench_f2/duv/ALUSrc_ID
add wave -noupdate -expand -group ID /testbench_f2/duv/RegWrite_ID
add wave -noupdate -expand -group EX /testbench_f2/duv/u_DataPath/ALUSrc_EX
add wave -noupdate -expand -group EX /testbench_f2/duv/u_DataPath/PC_EX
add wave -noupdate -expand -group EX /testbench_f2/duv/u_DataPath/Imm_Gen_Out_EX
add wave -noupdate -expand -group EX /testbench_f2/duv/u_DataPath/ALU_result_EX
add wave -noupdate -expand -group MEM /testbench_f2/duv/ALUresult_MEM
add wave -noupdate -expand -group MEM /testbench_f2/duv/MemRead_MEM
add wave -noupdate -expand -group MEM /testbench_f2/duv/MemWrite_MEM
add wave -noupdate -expand -group WB /testbench_f2/duv/u_DataPath/RegWrite_WB
add wave -noupdate -expand -group WB /testbench_f2/duv/u_DataPath/Write_register_WB
add wave -noupdate -expand -group WB /testbench_f2/duv/u_DataPath/Write_data_reg_WB
add wave -noupdate -expand -group REGISTROS /testbench_f2/duv/u_DataPath/u_registers/registros
add wave -noupdate -expand -group RAM /testbench_f2/RAM_inst/memory


# 4. Ver las formas de onda
#add wave -r /*

#5. Añadir señal con los valores almacenados en la memoria RAM
add wave  \
sim:/testbench_f2/RAM_inst/memory

#Añadir señal con los valores de los registros
add wave -position insertpoint  \
sim:/testbench_f2/duv/u_DataPath/u_registers/registros

# 6. Ejecutar la simulación completa
run -all