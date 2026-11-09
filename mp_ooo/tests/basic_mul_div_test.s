.align 4
.section .text
.globl _start

_start:
    addi x1, x0, -100
    addi x2, x0, 7

    mul  x5, x1, x2
    mulh x6, x1, x2
    div  x7, x1, x2
    rem  x8, x1, x2

halt:
    slti x0, x0, -256