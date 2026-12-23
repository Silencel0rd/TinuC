

# 1. Compilar los archivos del diseño
vlog -sv ALU.sv

# 2. Compilar el testbench
vlog -sv tb_ALU.sv

# 3. Iniciar la simulación con optimizaciones de visibilidad habilitadas
vsim -voptargs="+acc" work.tb_ALU

# 4. Ver las formas de onda (Waveforms
add wave -r /*

# 5. Inspeccionar la Cobertura Funcional
#coverage open

# 6. Ejecutar la simulación completa
run -all