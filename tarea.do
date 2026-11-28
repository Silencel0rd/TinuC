cd {C:\Users\Propietario\Documents\TELECO\3o_Carrera\ISDIG\TAREA2\SystemVerilog}

# 1. Compilar los archivos del diseño del hardware (DUT) y del modelo
vlog -sv RAM.sv

# 2. Compilar el testbench avanzado
vlog -sv tb_RAM_basic.sv

# 3. Iniciar la simulación con optimizaciones de visibilidad habilitadas
vsim -voptargs="+acc" work.tb_RAM_basic

# 4. Ver las formas de onda (Waveforms
add wave -r /*

# 5. Inspeccionar la Cobertura Funcional
#coverage open

# 6. Ejecutar la simulación completa
run -all

