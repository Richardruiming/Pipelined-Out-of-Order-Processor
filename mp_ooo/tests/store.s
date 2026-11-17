store.s:
.align 4
.section .text
.globl _start
_start:
addi x4, x0, 20
nop
nop
nop
nop
nop
nop
nop
nop
nop
sw x3, 0(x4)
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop
nop

halt:
    slti x0, x0, -256