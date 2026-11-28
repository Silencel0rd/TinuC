.text                         
addi x31, x0, 0               
addi x1, x0, 1                
addi x2, x0, 2                

#Comprobación SUB:
addi x4, x0, 1				# Resultado esperado: 1
sub x3, x2, x1				# 2 - 1 = 1
bne x3, x4, error             

#Comprobación SLTU:
sltu x10, x1, x2
bne x4, x10, error            

# Comprobar que 2 < 1 da 0
sltu x10, x2, x1              
bne x10, x0, error            

# Comprobar la interpretación sin signo de -1
addi x8, x0, -1               
sltu x10, x8, x2             
bne x10, x0, error            

#Comprobación SLTIU:
sltiu x10, x2, 3
bne x4, x10, error            

# Comprobar que 2 < 2 da 0
sltiu x10, x2, 2             
bne x10, x0, error            

# Sin signo, -1 es 4294967295 y no es menor que 3
sltiu x10, x8, 3              
bne x10, x0, error            

#Comprobación AND:
addi x4, x0, 0b0101
addi x5, x0, 0b0011
addi x6, x0, 0b0001
and x7, x4, x5
bne x7, x6, error             

#Comprobación OR:
addi x6, x0, 0b0111
or x7, x4, x5
bne x7, x6, error             

#Comprobación XOR:
addi x6, x0, 0b0110
xor x7, x4, x5
bne x7, x6, error             

#Comprobación ANDI:
addi x6, x0, 0b0001
andi x7, x4, 0b0011
bne x7, x6, error             

#Comprobación ORI:
addi x6, x0, 0b0111
ori x7, x4, 0b0011
bne x7, x6, error             

#Comprobación XORI:
addi x1, x0, 0b01110000   # Resultado esperado: 112
addi x2, x0, -1           # x2 = 0xFFFFFFFF
xori x2, x2, -113         # 0xFFFFFFFF XOR 0xFFFFFF8F = 112
bne x2, x1, error        

#Comprobación SLL:
addi x1, x0, 0b01110000   # Resultado esperado: 112
addi x2, x0, 0b1110       # Valor inicial: 14
addi x3, x0, 3
sll x2, x2, x3            # 14 << 3 = 112
bne x2, x1, error        

#Comprobación SRL:
addi x1, x0, 1            # Resultado esperado: 1
addi x2, x0, -2           # x2 = 0xFFFFFFFE
addi x3, x0, 31
srl x2, x2, x3            # Desplaza rellenando con ceros
bne x2, x1, error        

#Comprobación SRA:
addi x1, x0, -8           # Resultado esperado: -8
addi x2, x0, -64
addi x3, x0, 3
sra x2, x2, x3            # Desplaza conservando el signo
bne x2, x1, error        

#Comprobación SLLI:
addi x1, x0, 0b01110000   # Resultado esperado: 112
addi x2, x0, 0b1110
slli x2, x2, 3
bne x2, x1, error        

#Comprobación SRLI:
addi x1, x0, 1
addi x2, x0, -2
srli x2, x2, 31
bne x2, x1, error        

#Comprobación SRAI:
addi x1, x0, -8
addi x2, x0, -64
srai x2, x2, 3
bne x2, x1, error        

#Comprobación LUI:
lui x1, 1               # x1 = 0x00001000 = 4096
addi x2, x0, 1
slli x2, x2, 12         # Resultado esperado: 4096
bne x1, x2, error       

#Comprobación AUIPC:
auipc x1, 0             # Dirección de esta instrucción
auipc x2, 0             # Dirección de la siguiente: 4 bytes más
addi x1, x1, 4
bne x1, x2, error       

# Comprobar también AUIPC con inmediato distinto de cero
auipc x1, 0             
auipc x2, 1             
lui x3, 1               
addi x3, x3, 4          
add x1, x1, x3          
bne x1, x2, error       

# Todas las comprobaciones han pasado
addi x31, x0, 1               
beq x0, x0, fin               

error:                       
addi x31, x0, -1              

fin: