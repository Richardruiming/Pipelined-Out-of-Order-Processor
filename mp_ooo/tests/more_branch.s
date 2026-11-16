
.align 4
.section .text
.globl _start

_start:
    li   t0, 5
    li   t1, 0

loop:
    addi t0, t0, -1
    addi t1, t1, 1
    bnez t0, loop

    # Branch should NOT be taken
    beq  t0, t1, wrong_path

    # Branch should be taken
    beq  t0, x0, correct_path

wrong_path:
    # These instructions should never commit
    addi t2, x0, 99
    addi t3, x0, 99
    addi t4, x0, 99

correct_path:
    addi t2, x0, 10
    addi t3, x0, 20
    addi t4, x0, 30

    nop
    nop
    nop
    nop
    nop

halt:
    slti x0, x0, -256
