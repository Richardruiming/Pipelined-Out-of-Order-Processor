store.s:
.align 4
.section .text
.globl _start
_start:
lui x4, 0xaaaab
addi x3, x0, 0x55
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
lw x5, 0(x4)
lw x7, 0(x4)
lb x6, 0(x4)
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