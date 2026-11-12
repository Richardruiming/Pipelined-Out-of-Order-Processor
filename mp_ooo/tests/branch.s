branch.s:
.align 4
.section .text
.globl _start
_start:
    li   t0, 5          # 1. Initialize counter (t0 = 5)
loop:
    # --- Put your loop body instructions here ---

    addi t0, t0, -1     # 2. Decrement counter (t0 = t0 - 1)
    bnez t0, loop       # 3. Branch back to 'loop' if t0 != 0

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


