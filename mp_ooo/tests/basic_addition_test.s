ooo_test.s:
.align 4
.section .text
.globl _start
    # Simple test for execute stage 
_start:
addi x4, x5, 5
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