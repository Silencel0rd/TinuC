# SERIE FIBONACCI. GUARDAR LOS 10 ELEMENTOS DE LA SERIE DE FIBONACCI
la x8,mem_datos	# Guardar el primer elemento de la memoria de datos, la posición de A0 (load address). En x0 guarda A[0]
addi x1, x0, 10 # x1 = Guardar los 10 elementos de la serie de Fibonacci
addi x2, x0, 0    # x2 = Primer elemento de la serie
addi x3, x0, 1	# x3 = Segundo elemento de la serie
sw x2, 0(x0)	# x2 = Guardar el primer elemento en la memoria
addi x8, x8, 4	# Actualizar la dirección de memoria
sw x3, 0(x8) 	
addi x5, x0, 2	# Ya hay 2 elementos guardados de la serie de fibonacciç
loop: beq x5, x1 fin		
add x2, x2, x3
addi x8, x8, 4
sw x2, 0(x8)
addi x5, x5, 1
beq x5, x1 fin
add x3, x3, x2
addi x8, x8, 4
sw x3, 0(x8)
addi x5, x5, 1
beq x0, x0 loop
fin:

done:
.data    		 # Después de la intruccion, empienza la memoria de datos 
mem_datos: 
