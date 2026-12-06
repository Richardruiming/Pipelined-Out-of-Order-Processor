branch.s:
.align 4
.section .text
.globl _start
_start:
    li   t0, 500    
loop:
    addi t0, t0, -1   
    bnez t0, loop    

li   t0, 5 
li   t0, 5 
li   t0, 5 
li   t0, 5 
li   t0, 5 
li   t0, 5 
li   t0, 5 
li   t0, 5 
li   t0, 5 
li   t0, 5 
li   t0, 5 

halt:
    slti x0, x0, -256


