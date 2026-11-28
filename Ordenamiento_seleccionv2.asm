.data
cantidad: .word 8
lista: .word 6, 8, 4, 2, 9, 3, 5, 7

.text
    la   x11, lista       # Dirección inicial de la lista
    la   x13, cantidad    # Dirección donde está guardada la cantidad
    lw   x12, 0(x13)      # x12 = cantidad de elementos
    
ordenar:
    slti x10, x12, 2      # ¿Quedan menos de 2 elementos?(¿x12<2?) x10 = 1 si sí y x10 = 0 si no.
    bne  x10, x0, fin     # Si es así, ya termina (x10 = 1 =/= x0 = 0). Si no, sigue (x10 = 0 = x0)

    lw   x7, 0(x11)       # Primer valor de esta vuelta, mínimo provisional
    addi x9, x11, 0       # Dirección del mínimo provisional
    addi x5, x11, 4       # Empezamos a buscar en el siguiente elemento (las palabras, word, van de 4 en 4)
    addi x6, x12, -1      # Cantidad de elementos que vamos a examinar

buscar:
    beq  x6, x0, intercambiar  # Si acabamos la búsqueda, colocar el mínimo

    lw   x8, 0(x5)        # Leemos el elemento actual
    slt  x10, x8, x7      # ¿Es menor que el mínimo provisional?
    beq  x10, x0, avanzar # Si no lo es, seguimos buscando

    addi x7, x8, 0        # Guardamos el nuevo mínimo
    addi x9, x5, 0        # Guardamos su dirección

avanzar:
    addi x5, x5, 4        # Pasamos al siguiente elemento
    addi x6, x6, -1       # Queda un elemento menos por examinar
    beq  x0, x0, buscar   # Repetimos la búsqueda

intercambiar:
    lw   x8, 0(x11)       # Guardamos el valor de la posición que ordenamos
    sw   x7, 0(x11)       # Colocamos el mínimo en esa posición
    sw   x8, 0(x9)        # Colocamos el valor anterior donde estaba el mínimo

    addi x11, x11, 4      # La siguiente posición será la que toque ordenar
    addi x12, x12, -1     # Queda un elemento menos por ordenar
    beq  x0, x0, ordenar  # Empezamos otra pasada

fin: 

    #Fin del programa