transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -sv -work work +incdir+C:/Users/Propietario/Documents/TELECO/3o_Carrera/ISDIG/TAREA2/SystemVerilog {C:/Users/Propietario/Documents/TELECO/3o_Carrera/ISDIG/TAREA2/SystemVerilog/RAM.sv}

vlog -sv -work work +incdir+C:/Users/Propietario/Documents/TELECO/3o_Carrera/ISDIG/TAREA2/SystemVerilog {C:/Users/Propietario/Documents/TELECO/3o_Carrera/ISDIG/TAREA2/SystemVerilog/tb_RAM_basic.sv}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneive_ver -L rtl_work -L work -voptargs="+acc"  tb_RAM_basic

add wave *
view structure
view signals
run -all
