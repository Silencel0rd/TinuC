

# 1. Compilar los archivos del diseño
vlog -sv Registers.sv

# 2. Compilar el testbench
vlog -sv tb_Registers.sv

# 3. Iniciar la simulación con optimizaciones de visibilidad habilitadas
vsim -voptargs="+acc" work.tb_Registers

# 4. Ver las formas de onda (Waveforms
add wave -r /*

# 5. Inspeccionar la Cobertura Funcional
#coverage open

# 6. Ejecutar la simulación completa
run -all