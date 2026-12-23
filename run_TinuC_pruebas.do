# --------------------------------------------------------------------
# Script de simulación en QuestaSim para TinuC
# --------------------------------------------------------------------

vlib work
vlog -reportprogress 300 -sv Registers.sv ImmGen.sv ALU.sv Control.sv ALUControl.sv ControlPath.sv DataPath.sv Core_RV32I.sv IMEM.sv DMEM.sv MemoryController.sv GPIO.sv TinuC.sv tb_TinuC.sv

vsim -gui work.tb_TinuC -voptargs=+acc

view wave

add wave -divider "Reloj y Reset"
add wave sim:/tb_TinuC/CLK
add wave sim:/tb_TinuC/RESET_N

add wave -divider "GPIO Externo (DE2-115)"
add wave -radix hexadecimal sim:/tb_TinuC/DIN
add wave -radix hexadecimal sim:/tb_TinuC/DOUT

add wave -divider "Core -> IMEM / MemoryController"
add wave -radix hexadecimal sim:/tb_TinuC/dut/iaddr
add wave -radix hexadecimal sim:/tb_TinuC/dut/idata
add wave -radix hexadecimal sim:/tb_TinuC/dut/daddr
add wave -radix hexadecimal sim:/tb_TinuC/dut/ddata_w
add wave -radix hexadecimal sim:/tb_TinuC/dut/ddata_r
add wave sim:/tb_TinuC/dut/d_rw

add wave -divider "MemoryController -> DMEM / GPIO"
add wave -radix hexadecimal sim:/tb_TinuC/dut/mem0_addr
add wave -radix hexadecimal sim:/tb_TinuC/dut/mem0_dw
add wave -radix hexadecimal sim:/tb_TinuC/dut/mem0_dr
add wave sim:/tb_TinuC/dut/mem0_ena
add wave sim:/tb_TinuC/dut/mem0_rw
add wave -radix hexadecimal sim:/tb_TinuC/dut/mem1_dout
add wave -radix hexadecimal sim:/tb_TinuC/dut/mem1_din
add wave sim:/tb_TinuC/dut/mem1_ena

add wave -divider "Depuracion programa_gpio (Core y MEM_CTRL)"
add wave sim:/tb_TinuC/dut/u_mem_ctrl/sel_gpio
add wave -radix hexadecimal sim:/tb_TinuC/dut/u_core/u_DataPath/PC_IF
add wave -radix hexadecimal sim:/tb_TinuC/dut/u_core/u_DataPath/ALUresult_MEM
add wave sim:/tb_TinuC/dut/u_core/u_DataPath/Branch_Taken_MEM
add wave -radix hexadecimal sim:/tb_TinuC/dut/u_core/u_DataPath/u_registers/registros[5]
add wave -radix hexadecimal sim:/tb_TinuC/dut/u_core/u_DataPath/u_registers/registros[6]

run -all

wave zoom full
examine -radix hexadecimal sim:/tb_TinuC/dut/u_imem/memory[0:15]