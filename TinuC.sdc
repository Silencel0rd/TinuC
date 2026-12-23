# Reloj principal de la DE2-115: 50 MHz (periodo 20.000 ns)
create_clock -name {CLK} -period 20.000 -waveform { 0.000 10.000 } [get_ports {CLK}]

# Incertidumbre conservadora de reloj (opcional pero recomendable)
derive_clock_uncertainty

# Evitar falsos caminos en el reset asíncrono activo en bajo
set_false_path -from [get_ports {RESET_N}]

# Cortesía para entradas/salidas estáticas de placa (SW / LEDR) en pruebas iniciales
set_false_path -from [get_ports {DIN[*]}]
set_false_path -to   [get_ports {DOUT[*]}]