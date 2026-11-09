ooo_test.s:
.align 4
.section .text
.globl _start
    # This program will provide a simple test for
    # demonstrating OOO-ness

    # This test is NOT exhaustive
_start:
add x4, x5, x6
lw x2, 0(x5)
add x7, x8, x9
lw x2, 0(x5)
xor x7, x8, x9
sll x10, x11, x12
and x13, x14, x15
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
