# --------------------------------------------------------------------
# Script de simulación en QuestaSim para Fase 3 (tb_f3)
# --------------------------------------------------------------------

vlib work
vlog -reportprogress 300 -sv +cover \
    ROM.sv \
    RAM.sv \
    Registers.sv \
    ImmGen.sv \
    ALU.sv \
    Control.sv \
    ALUControl.sv \
    ControlPath.sv \
    DataPath.sv \
    Core_RV32I_versionF1yF2.sv \
    tb_f3.sv

vsim -gui -coverage work.tb_f3 -voptargs=+acc

view wave
view coverage

add wave -divider "Reloj y Reset"
add wave sim:/tb_f3/CLK
add wave sim:/tb_f3/RESET_N

add wave -divider "Etapas IF / ID"
add wave -radix hexadecimal sim:/tb_f3/PC_IF
add wave -radix hexadecimal sim:/tb_f3/Instruction_IF
add wave -radix hexadecimal sim:/tb_f3/dut/PC_ID
add wave -radix hexadecimal sim:/tb_f3/dut/Instruction_ID

add wave -divider "Etapas EX / MEM / WB"
add wave -radix hexadecimal sim:/tb_f3/ALUresult_MEM
add wave -radix hexadecimal sim:/tb_f3/WriteData_MEM
add wave -radix hexadecimal sim:/tb_f3/ReadData_MEM
add wave sim:/tb_f3/MemRead_MEM
add wave sim:/tb_f3/MemWrite_MEM
add wave sim:/tb_f3/dut/RegWrite_WB

run -all
coverage save cov_f3.ucdb