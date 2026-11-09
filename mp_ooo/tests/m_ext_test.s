m_ext_test.s:
.align 4
.section .text
.globl _start
_start:
    li x1, 100
    li x2, -7
    li x3, 0
    li x4, 0x80000000
    li x5, -1
    mul    x10, x1, x2
    mulh   x11, x2, x2
    mulhsu x12, x2, x1
    mulhu  x13, x2, x1
    div    x14, x1, x2
    divu   x15, x1, x1
    rem    x16, x1, x2
    remu   x17, x1, x2
    div    x18, x1, x3     # div by 0 -> -1
    divu   x19, x1, x3     # -> 0xffffffff
    rem    x20, x1, x3     # -> x1
    remu   x21, x1, x3
    div    x22, x4, x5     # overflow -> 0x80000000
    rem    x23, x4, x5     # overflow -> 0
    addi   x24, x10, 5
    sub    x25, x24, x14
    slli   x26, x25, 3
    sra    x27, x26, x1
    slt    x28, x2, x1
    sltu   x29, x2, x1
    xori   x30, x29, 0x55
    nop
    nop
    nop
halt:
    slti x0, x0, -256
