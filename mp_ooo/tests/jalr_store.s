.align 4
.section .text
.globl _start
_start:
    lui x2, 0xaaaac
    addi x2, x2, 0x100
    lui x6, 0xaaaab
    addi x1, x0, 0
    auipc x1, 0
    jalr x1, 36(x1)
    nop
    nop
    nop
    nop
    nop
    nop
done:
    beq x0, x0, done
func:
    addi x2, x2, -128
    lw x13, 0(x6)
    lw x14, 4(x6)
    li x15, 1
    sh x13, 12(x2)
    sh x14, 14(x2)
    slli x16, x16, 1
    sw x1, 124(x2)
    lw x5, 124(x2)
    ret
