.align 4
.section .text
.globl _start

# ECE 411 RV32IM OOO functional + performance stress test
# Instructions restricted to RV32I register-register, register-immediate, MUL, DIV.
# No loads/stores/branches/jumps; no pseudo-instructions needed.
# Count retired instructions (not fetched/issued) for IPC.
# RVFI order / ROB commits MUST remain in program order.
# Independent ALU ops can WRITE BACK before an older slow MUL/DIV.
# Division is RISC-V signed DIV (truncation toward zero).

_start:

# ========================================================================
# phase_01_init
# Initialize every writable register using only ADDI; reserve x29=0, x30=3, x31=-1
# ========================================================================
phase_01_init:
    addi x1, x0, -372          
    addi x2, x0, -275          
    addi x3, x0, -178          
    addi x4, x0, -81           
    addi x5, x0, 16            
    addi x6, x0, 113           
    addi x7, x0, 210           
    addi x8, x0, 307           
    addi x9, x0, 404           
    addi x10, x0, -500         
    addi x11, x0, -403         
    addi x12, x0, -306         
    addi x13, x0, -209         
    addi x14, x0, -112         
    addi x15, x0, -15          
    addi x16, x0, 82           
    addi x17, x0, 179          
    addi x18, x0, 276          
    addi x19, x0, 373          
    addi x20, x0, 470          
    addi x21, x0, -434         
    addi x22, x0, -337         
    addi x23, x0, -240         
    addi x24, x0, -143         
    addi x25, x0, -46          
    addi x26, x0, 51           
    addi x27, x0, 148          
    addi x28, x0, 245          
    addi x29, x0, 0            
    addi x30, x0, 3            
    addi x31, x0, -1           

# ========================================================================
# phase_02_alu_correctness
# Full RV32I ALU mix: signed/unsigned compare, shifts, negatives, immediate sign extension
# ========================================================================
phase_02_alu_correctness:
    add x1, x3, x4             
    addi x14, x12, -2048       
    sub x27, x21, x18          
    xori x12, x2, -1024        
    xor x25, x11, x4           
    ori x10, x20, -255         
    or x23, x1, x18            
    andi x8, x10, -32          
    and x21, x19, x4           
    slli x6, x28, 12           
    sll x19, x9, x18           
    srli x4, x18, 15           
    srl x17, x27, x4           
    srai x2, x8, 18            
    sra x15, x17, x18          
    slti x28, x26, 7           
    slt x13, x7, x4            
    sltiu x26, x16, 31         
    sltu x11, x25, x18         
    addi x24, x6, 32           
    add x9, x15, x4            
    xori x22, x24, 127         
    sub x7, x5, x18            
    ori x20, x14, 255          
    xor x5, x23, x4            
    andi x18, x4, 1023         
    or x3, x13, x18            
    slli x16, x22, 7           
    and x1, x3, x4             
    srli x14, x12, 10          
    sll x27, x21, x18          
    srai x12, x2, 13           
    srl x25, x11, x4           
    slti x10, x20, -255        
    sra x23, x1, x18           
    sltiu x8, x10, -32         
    slt x21, x19, x4           
    addi x6, x28, -1           
    sltu x19, x9, x18          
    xori x4, x18, 0            
    add x17, x27, x4           
    ori x2, x8, 1              
    sub x15, x17, x18          
    andi x28, x26, 7           
    xor x13, x7, x4            
    slli x26, x16, 2           
    or x11, x25, x18           
    srli x24, x6, 5            
    and x9, x15, x4            
    srai x22, x24, 8           
    sll x7, x5, x18            
    slti x20, x14, 255         
    srl x5, x23, x4            
    sltiu x18, x4, 1023        
    sra x3, x13, x18           
    addi x16, x22, 2047        
    slt x1, x3, x4             
    xori x14, x12, -2048       
    sltu x27, x21, x18         
    ori x12, x2, -1024         
    add x25, x11, x4           
    andi x10, x20, -255        
    sub x23, x1, x18           
    slli x8, x10, 29           
    xor x21, x19, x4           
    srli x6, x28, 0            
    or x19, x9, x18            
    srai x4, x18, 3            
    and x17, x27, x4           
    slti x2, x8, 1             
    sll x15, x17, x18          
    sltiu x28, x26, 7          
    srl x13, x7, x4            
    addi x26, x16, 31          
    sra x11, x25, x18          
    xori x24, x6, 32           
    slt x9, x15, x4            
    ori x22, x24, 127          
    sltu x7, x5, x18           
    andi x20, x14, 255         
    add x5, x23, x4            
    slli x18, x4, 24           
    sub x3, x13, x18           
    srli x16, x22, 27          
    xor x1, x3, x4             
    srai x14, x12, 30          
    or x27, x21, x18           
    slti x12, x2, -1024        
    and x25, x11, x4           
    sltiu x10, x20, -255       
    sll x23, x1, x18           
    addi x8, x10, -32          
    srl x21, x19, x4           
    xori x6, x28, -1           
    sra x19, x9, x18           
    ori x4, x18, 0             
    slt x17, x27, x4           
    andi x2, x8, 1             
    sltu x15, x17, x18         
    slli x28, x26, 19          
    add x13, x7, x4            
    srli x26, x16, 22          
    sub x11, x25, x18          
    srai x24, x6, 25           
    xor x9, x15, x4            
    slti x22, x24, 127         
    or x7, x5, x18             
    sltiu x20, x14, 255        
    and x5, x23, x4            
    addi x18, x4, 1023         
    sll x3, x13, x18           
    xori x16, x22, 2047        
    srl x1, x3, x4             
    ori x14, x12, -2048        
    sra x27, x21, x18          
    andi x12, x2, -1024        
    slt x25, x11, x4           
    slli x10, x20, 14          
    sltu x23, x1, x18          
    srli x8, x10, 17           
    add x21, x19, x4           
    srai x6, x28, 20           
    sub x19, x9, x18           
    slti x4, x18, 0            
    xor x17, x27, x4           
    sltiu x2, x8, 1            
    or x15, x17, x18           
    addi x28, x26, 7           
    and x13, x7, x4            
    xori x26, x16, 31          
    sll x11, x25, x18          
    ori x24, x6, 32            
    srl x9, x15, x4            
    andi x22, x24, 127         
    sra x7, x5, x18            
    slli x20, x14, 9           
    slt x5, x23, x4            
    srli x18, x4, 12           
    sltu x3, x13, x18          
    srai x16, x22, 15          
    add x1, x3, x4             
    slti x14, x12, -2048       
    sub x27, x21, x18          
    sltiu x12, x2, -1024       
    xor x25, x11, x4           
    addi x10, x20, -255        
    or x23, x1, x18            
    xori x8, x10, -32          
    and x21, x19, x4           
    ori x6, x28, -1            
    sll x19, x9, x18           
    andi x4, x18, 0            
    srl x17, x27, x4           
    slli x2, x8, 4             
    sra x15, x17, x18          
    srli x28, x26, 7           
    slt x13, x7, x4            
    srai x26, x16, 10          
    sltu x11, x25, x18         
    slti x24, x6, 32           
    add x9, x15, x4            
    sltiu x22, x24, 127        
    sub x7, x5, x18            
    addi x20, x14, 255         
    xor x5, x23, x4            
    xori x18, x4, 1023         
    or x3, x13, x18            
    ori x16, x22, 2047         
    and x1, x3, x4             
    andi x14, x12, -2048       
    sll x27, x21, x18          
    slli x12, x2, 31           
    srl x25, x11, x4           
    srli x10, x20, 2           
    sra x23, x1, x18           
    srai x8, x10, 5            
    slt x21, x19, x4           
    slti x6, x28, -1           
    sltu x19, x9, x18          
    sltiu x4, x18, 0           
    add x17, x27, x4           
    addi x2, x8, 1             
    sub x15, x17, x18          
    xori x28, x26, 7           
    xor x13, x7, x4            
    ori x26, x16, 31           
    or x11, x25, x18           
    andi x24, x6, 32           
    and x9, x15, x4            
    slli x22, x24, 26          
    sll x7, x5, x18            
    srli x20, x14, 29          
    srl x5, x23, x4            
    srai x18, x4, 0            
    sra x3, x13, x18           
    slti x16, x22, 2047        
    slt x1, x3, x4             
    sltiu x14, x12, -2048      
    sltu x27, x21, x18         
    addi x12, x2, -1024        
    add x25, x11, x4           
    xori x10, x20, -255        
    sub x23, x1, x18           
    ori x8, x10, -32           
    xor x21, x19, x4           
    andi x6, x28, -1           
    or x19, x9, x18            
    slli x4, x18, 21           
    and x17, x27, x4           
    srli x2, x8, 24            
    sll x15, x17, x18          
    srai x28, x26, 27          
    srl x13, x7, x4            
    slti x26, x16, 31          
    sra x11, x25, x18          
    sltiu x24, x6, 32          
    slt x9, x15, x4            
    addi x22, x24, 127         
    sltu x7, x5, x18           
    xori x20, x14, 255         
    add x5, x23, x4            
    ori x18, x4, 1023          
    sub x3, x13, x18           
    andi x16, x22, 2047        
    xor x1, x3, x4             
    slli x14, x12, 16          
    or x27, x21, x18           
    srli x12, x2, 19           
    and x25, x11, x4           
    srai x10, x20, 22          
    sll x23, x1, x18           
    slti x8, x10, -32          
    srl x21, x19, x4           
    sltiu x6, x28, -1          
    sra x19, x9, x18           
    addi x4, x18, 0            
    slt x17, x27, x4           
    xori x2, x8, 1             
    sltu x15, x17, x18         
    ori x28, x26, 7            

# ========================================================================
# phase_03_raw_chains
# Long RAW chains plus bypass forwarding and same-register read/write
# ========================================================================
phase_03_raw_chains:
    addi x1, x1, -6            
    xor x1, x1, x11            
    slli x1, x1, 1             
    sub x1, x1, x11            
    addi x1, x1, -2            
    xor x1, x1, x11            
    slli x1, x1, 1             
    sub x1, x1, x11            
    addi x1, x1, 2             
    xor x1, x1, x11            
    slli x1, x1, 1             
    sub x1, x1, x11            
    addi x1, x1, 6             
    xor x1, x1, x11            
    slli x1, x1, 1             
    sub x1, x1, x11            
    addi x1, x1, -3            
    xor x1, x1, x11            
    slli x1, x1, 1             
    sub x1, x1, x11            
    addi x1, x1, 1             
    xor x1, x1, x11            
    slli x1, x1, 1             
    sub x1, x1, x11            
    addi x2, x2, -6            
    xor x2, x2, x12            
    slli x2, x2, 1             
    sub x2, x2, x12            
    addi x2, x2, -2            
    xor x2, x2, x12            
    slli x2, x2, 1             
    sub x2, x2, x12            
    addi x2, x2, 2             
    xor x2, x2, x12            
    slli x2, x2, 1             
    sub x2, x2, x12            
    addi x2, x2, 6             
    xor x2, x2, x12            
    slli x2, x2, 1             
    sub x2, x2, x12            
    addi x2, x2, -3            
    xor x2, x2, x12            
    slli x2, x2, 1             
    sub x2, x2, x12            
    addi x2, x2, 1             
    xor x2, x2, x12            
    slli x2, x2, 1             
    sub x2, x2, x12            
    addi x3, x3, -6            
    xor x3, x3, x13            
    slli x3, x3, 1             
    sub x3, x3, x13            
    addi x3, x3, -2            
    xor x3, x3, x13            
    slli x3, x3, 1             
    sub x3, x3, x13            
    addi x3, x3, 2             
    xor x3, x3, x13            
    slli x3, x3, 1             
    sub x3, x3, x13            
    addi x3, x3, 6             
    xor x3, x3, x13            
    slli x3, x3, 1             
    sub x3, x3, x13            
    addi x3, x3, -3            
    xor x3, x3, x13            
    slli x3, x3, 1             
    sub x3, x3, x13            
    addi x3, x3, 1             
    xor x3, x3, x13            
    slli x3, x3, 1             
    sub x3, x3, x13            
    addi x4, x4, -6            
    xor x4, x4, x14            
    slli x4, x4, 1             
    sub x4, x4, x14            
    addi x4, x4, -2            
    xor x4, x4, x14            
    slli x4, x4, 1             
    sub x4, x4, x14            
    addi x4, x4, 2             
    xor x4, x4, x14            
    slli x4, x4, 1             
    sub x4, x4, x14            
    addi x4, x4, 6             
    xor x4, x4, x14            
    slli x4, x4, 1             
    sub x4, x4, x14            
    addi x4, x4, -3            
    xor x4, x4, x14            
    slli x4, x4, 1             
    sub x4, x4, x14            
    addi x4, x4, 1             
    xor x4, x4, x14            
    slli x4, x4, 1             
    sub x4, x4, x14            
    addi x5, x5, -6            
    xor x5, x5, x15            
    slli x5, x5, 1             
    sub x5, x5, x15            
    addi x5, x5, -2            
    xor x5, x5, x15            
    slli x5, x5, 1             
    sub x5, x5, x15            
    addi x5, x5, 2             
    xor x5, x5, x15            
    slli x5, x5, 1             
    sub x5, x5, x15            
    addi x5, x5, 6             
    xor x5, x5, x15            
    slli x5, x5, 1             
    sub x5, x5, x15            
    addi x5, x5, -3            
    xor x5, x5, x15            
    slli x5, x5, 1             
    sub x5, x5, x15            
    addi x5, x5, 1             
    xor x5, x5, x15            
    slli x5, x5, 1             
    sub x5, x5, x15            
    addi x6, x6, -6            
    xor x6, x6, x16            
    slli x6, x6, 1             
    sub x6, x6, x16            
    addi x6, x6, -2            
    xor x6, x6, x16            
    slli x6, x6, 1             
    sub x6, x6, x16            
    addi x6, x6, 2             
    xor x6, x6, x16            
    slli x6, x6, 1             
    sub x6, x6, x16            
    addi x6, x6, 6             
    xor x6, x6, x16            
    slli x6, x6, 1             
    sub x6, x6, x16            
    addi x6, x6, -3            
    xor x6, x6, x16            
    slli x6, x6, 1             
    sub x6, x6, x16            
    addi x6, x6, 1             
    xor x6, x6, x16            
    slli x6, x6, 1             
    sub x6, x6, x16            
    addi x7, x7, -6            
    xor x7, x7, x17            
    slli x7, x7, 1             
    sub x7, x7, x17            
    addi x7, x7, -2            
    xor x7, x7, x17            
    slli x7, x7, 1             
    sub x7, x7, x17            
    addi x7, x7, 2             
    xor x7, x7, x17            
    slli x7, x7, 1             
    sub x7, x7, x17            
    addi x7, x7, 6             
    xor x7, x7, x17            
    slli x7, x7, 1             
    sub x7, x7, x17            
    addi x7, x7, -3            
    xor x7, x7, x17            
    slli x7, x7, 1             
    sub x7, x7, x17            
    addi x7, x7, 1             
    xor x7, x7, x17            
    slli x7, x7, 1             
    sub x7, x7, x17            
    addi x8, x8, -6            
    xor x8, x8, x18            
    slli x8, x8, 1             
    sub x8, x8, x18            
    addi x8, x8, -2            
    xor x8, x8, x18            
    slli x8, x8, 1             
    sub x8, x8, x18            
    addi x8, x8, 2             
    xor x8, x8, x18            
    slli x8, x8, 1             
    sub x8, x8, x18            
    addi x8, x8, 6             
    xor x8, x8, x18            
    slli x8, x8, 1             
    sub x8, x8, x18            
    addi x8, x8, -3            
    xor x8, x8, x18            
    slli x8, x8, 1             
    sub x8, x8, x18            
    addi x8, x8, 1             
    xor x8, x8, x18            
    slli x8, x8, 1             
    sub x8, x8, x18            

# ========================================================================
# phase_04_waw_war
# Back-to-back WAW on destinations, WAR on sources, and cross-register dependence
# ========================================================================
phase_04_waw_war:
    add x1, x2, x3             
    xor x1, x1, x3             
    addi x2, x2, -7            
    sub x3, x1, x2             
    or x1, x3, x2              
    add x4, x5, x6             
    xor x4, x4, x6             
    addi x5, x5, -6            
    sub x6, x4, x5             
    or x4, x6, x5              
    add x7, x8, x9             
    xor x7, x7, x9             
    addi x8, x8, -5            
    sub x9, x7, x8             
    or x7, x9, x8              
    add x10, x11, x12          
    xor x10, x10, x12          
    addi x11, x11, -4          
    sub x12, x10, x11          
    or x10, x12, x11           
    add x13, x14, x15          
    xor x13, x13, x15          
    addi x14, x14, -3          
    sub x15, x13, x14          
    or x13, x15, x14           
    add x16, x17, x18          
    xor x16, x16, x18          
    addi x17, x17, -2          
    sub x18, x16, x17          
    or x16, x18, x17           
    add x19, x20, x1           
    xor x19, x19, x1           
    addi x20, x20, -1          
    sub x1, x19, x20           
    or x19, x1, x20            
    add x2, x3, x4             
    xor x2, x2, x4             
    addi x3, x3, 0             
    sub x4, x2, x3             
    or x2, x4, x3              
    add x5, x6, x7             
    xor x5, x5, x7             
    addi x6, x6, 1             
    sub x7, x5, x6             
    or x5, x7, x6              
    add x8, x9, x10            
    xor x8, x8, x10            
    addi x9, x9, 2             
    sub x10, x8, x9            
    or x8, x10, x9             
    add x11, x12, x13          
    xor x11, x11, x13          
    addi x12, x12, 3           
    sub x13, x11, x12          
    or x11, x13, x12           
    add x14, x15, x16          
    xor x14, x14, x16          
    addi x15, x15, 4           
    sub x16, x14, x15          
    or x14, x16, x15           
    add x17, x18, x19          
    xor x17, x17, x19          
    addi x18, x18, 5           
    sub x19, x17, x18          
    or x17, x19, x18           
    add x20, x1, x2            
    xor x20, x20, x2           
    addi x1, x1, 6             
    sub x2, x20, x1            
    or x20, x2, x1             
    add x3, x4, x5             
    xor x3, x3, x5             
    addi x4, x4, 7             
    sub x5, x3, x4             
    or x3, x5, x4              
    add x6, x7, x8             
    xor x6, x6, x8             
    addi x7, x7, -7            
    sub x8, x6, x7             
    or x6, x8, x7              
    add x9, x10, x11           
    xor x9, x9, x11            
    addi x10, x10, -6          
    sub x11, x9, x10           
    or x9, x11, x10            
    add x12, x13, x14          
    xor x12, x12, x14          
    addi x13, x13, -5          
    sub x14, x12, x13          
    or x12, x14, x13           
    add x15, x16, x17          
    xor x15, x15, x17          
    addi x16, x16, -4          
    sub x17, x15, x16          
    or x15, x17, x16           
    add x18, x19, x20          
    xor x18, x18, x20          
    addi x19, x19, -3          
    sub x20, x18, x19          
    or x18, x20, x19           
    add x1, x2, x3             
    xor x1, x1, x3             
    addi x2, x2, -2            
    sub x3, x1, x2             
    or x1, x3, x2              
    add x4, x5, x6             
    xor x4, x4, x6             
    addi x5, x5, -1            
    sub x6, x4, x5             
    or x4, x6, x5              
    add x7, x8, x9             
    xor x7, x7, x9             
    addi x8, x8, 0             
    sub x9, x7, x8             
    or x7, x9, x8              
    add x10, x11, x12          
    xor x10, x10, x12          
    addi x11, x11, 1           
    sub x12, x10, x11          
    or x10, x12, x11           
    add x13, x14, x15          
    xor x13, x13, x15          
    addi x14, x14, 2           
    sub x15, x13, x14          
    or x13, x15, x14           
    add x16, x17, x18          
    xor x16, x16, x18          
    addi x17, x17, 3           
    sub x18, x16, x17          
    or x16, x18, x17           
    add x19, x20, x1           
    xor x19, x19, x1           
    addi x20, x20, 4           
    sub x1, x19, x20           
    or x19, x1, x20            
    add x2, x3, x4             
    xor x2, x2, x4             
    addi x3, x3, 5             
    sub x4, x2, x3             
    or x2, x4, x3              
    add x5, x6, x7             
    xor x5, x5, x7             
    addi x6, x6, 6             
    sub x7, x5, x6             
    or x5, x7, x6              
    add x8, x9, x10            
    xor x8, x8, x10            
    addi x9, x9, 7             
    sub x10, x8, x9            
    or x8, x10, x9             
    add x11, x12, x13          
    xor x11, x11, x13          
    addi x12, x12, -7          
    sub x13, x11, x12          
    or x11, x13, x12           
    add x14, x15, x16          
    xor x14, x14, x16          
    addi x15, x15, -6          
    sub x16, x14, x15          
    or x14, x16, x15           
    add x17, x18, x19          
    xor x17, x17, x19          
    addi x18, x18, -5          
    sub x19, x17, x18          
    or x17, x19, x18           
    add x20, x1, x2            
    xor x20, x20, x2           
    addi x1, x1, -4            
    sub x2, x20, x1            
    or x20, x2, x1             
    add x3, x4, x5             
    xor x3, x3, x5             
    addi x4, x4, -3            
    sub x5, x3, x4             
    or x3, x5, x4              
    add x6, x7, x8             
    xor x6, x6, x8             
    addi x7, x7, -2            
    sub x8, x6, x7             
    or x6, x8, x7              
    add x9, x10, x11           
    xor x9, x9, x11            
    addi x10, x10, -1          
    sub x11, x9, x10           
    or x9, x11, x10            
    add x12, x13, x14          
    xor x12, x12, x14          
    addi x13, x13, 0           
    sub x14, x12, x13          
    or x12, x14, x13           
    add x15, x16, x17          
    xor x15, x15, x17          
    addi x16, x16, 1           
    sub x17, x15, x16          
    or x15, x17, x16           
    add x18, x19, x20          
    xor x18, x18, x20          
    addi x19, x19, 2           
    sub x20, x18, x19          
    or x18, x20, x19           
    add x1, x2, x3             
    xor x1, x1, x3             
    addi x2, x2, 3             
    sub x3, x1, x2             
    or x1, x3, x2              
    add x4, x5, x6             
    xor x4, x4, x6             
    addi x5, x5, 4             
    sub x6, x4, x5             
    or x4, x6, x5              
    add x7, x8, x9             
    xor x7, x7, x9             
    addi x8, x8, 5             
    sub x9, x7, x8             
    or x7, x9, x8              
    add x10, x11, x12          
    xor x10, x10, x12          
    addi x11, x11, 6           
    sub x12, x10, x11          
    or x10, x12, x11           
    add x13, x14, x15          
    xor x13, x13, x15          
    addi x14, x14, 7           
    sub x15, x13, x14          
    or x13, x15, x14           
    add x16, x17, x18          
    xor x16, x16, x18          
    addi x17, x17, -7          
    sub x18, x16, x17          
    or x16, x18, x17           
    add x19, x20, x1           
    xor x19, x19, x1           
    addi x20, x20, -6          
    sub x1, x19, x20           
    or x19, x1, x20            
    add x2, x3, x4             
    xor x2, x2, x4             
    addi x3, x3, -5            
    sub x4, x2, x3             
    or x2, x4, x3              
    add x5, x6, x7             
    xor x5, x5, x7             
    addi x6, x6, -4            
    sub x7, x5, x6             
    or x5, x7, x6              
    add x8, x9, x10            
    xor x8, x8, x10            
    addi x9, x9, -3            
    sub x10, x8, x9            
    or x8, x10, x9             

# ========================================================================
# phase_05_mul_overtake
# Older MUL followed by independent 1-cycle ALU instructions; watch ROB completion order
# ========================================================================
phase_05_mul_overtake:
    mul x17, x1, x9             # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x1, x1, 1             
    xor x9, x9, x30            
    mul x18, x2, x10            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x2, x2, 1             
    xor x10, x10, x30          
    mul x19, x3, x11            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x3, x3, 1             
    xor x11, x11, x30          
    mul x20, x4, x12            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x4, x4, 1             
    xor x12, x12, x30          
    mul x21, x5, x13            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x5, x5, 1             
    xor x13, x13, x30          
    mul x22, x6, x14            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x6, x6, 1             
    xor x14, x14, x30          
    mul x23, x7, x15            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x7, x7, 1             
    xor x15, x15, x30          
    mul x24, x8, x16            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x8, x8, 1             
    xor x16, x16, x30          
    mul x17, x1, x9             # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x1, x1, 1             
    xor x9, x9, x30            
    mul x18, x2, x10            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x2, x2, 1             
    xor x10, x10, x30          
    mul x19, x3, x11            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x3, x3, 1             
    xor x11, x11, x30          
    mul x20, x4, x12            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x4, x4, 1             
    xor x12, x12, x30          
    mul x21, x5, x13            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x5, x5, 1             
    xor x13, x13, x30          
    mul x22, x6, x14            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x6, x6, 1             
    xor x14, x14, x30          
    mul x23, x7, x15            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x7, x7, 1             
    xor x15, x15, x30          
    mul x24, x8, x16            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x8, x8, 1             
    xor x16, x16, x30          
    mul x17, x1, x9             # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x1, x1, 1             
    xor x9, x9, x30            
    mul x18, x2, x10            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x2, x2, 1             
    xor x10, x10, x30          
    mul x19, x3, x11            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x3, x3, 1             
    xor x11, x11, x30          
    mul x20, x4, x12            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x4, x4, 1             
    xor x12, x12, x30          
    mul x21, x5, x13            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x5, x5, 1             
    xor x13, x13, x30          
    mul x22, x6, x14            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x6, x6, 1             
    xor x14, x14, x30          
    mul x23, x7, x15            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x7, x7, 1             
    xor x15, x15, x30          
    mul x24, x8, x16            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x8, x8, 1             
    xor x16, x16, x30          
    mul x17, x1, x9             # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x1, x1, 1             
    xor x9, x9, x30            
    mul x18, x2, x10            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x2, x2, 1             
    xor x10, x10, x30          
    mul x19, x3, x11            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x3, x3, 1             
    xor x11, x11, x30          
    mul x20, x4, x12            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x4, x4, 1             
    xor x12, x12, x30          
    mul x21, x5, x13            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x5, x5, 1             
    xor x13, x13, x30          
    mul x22, x6, x14            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x6, x6, 1             
    xor x14, x14, x30          
    mul x23, x7, x15            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x7, x7, 1             
    xor x15, x15, x30          
    mul x24, x8, x16            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x8, x8, 1             
    xor x16, x16, x30          
    mul x17, x1, x9             # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x1, x1, 1             
    xor x9, x9, x30            
    mul x18, x2, x10            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x2, x2, 1             
    xor x10, x10, x30          
    mul x19, x3, x11            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x3, x3, 1             
    xor x11, x11, x30          
    mul x20, x4, x12            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x4, x4, 1             
    xor x12, x12, x30          
    mul x21, x5, x13            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x5, x5, 1             
    xor x13, x13, x30          
    mul x22, x6, x14            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x6, x6, 1             
    xor x14, x14, x30          
    mul x23, x7, x15            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x7, x7, 1             
    xor x15, x15, x30          
    mul x24, x8, x16            # slow producer (watch writeback)
    add x25, x9, x10            # younger independent ALU
    xor x26, x11, x12          
    and x27, x13, x14          
    slli x28, x15, 2           
    addi x8, x8, 1             
    xor x16, x16, x30          

# ========================================================================
# phase_06_div_overtake
# Signed DIV with independent younger ALU; divisor is always 3 or -1
# ========================================================================
phase_06_div_overtake:
    div x13, x1, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x1, x1, -1            
    div x14, x2, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x2, x2, -1            
    div x15, x3, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x3, x3, -1            
    div x16, x4, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x4, x4, -1            
    div x17, x5, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x5, x5, -1            
    div x18, x6, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x6, x6, -1            
    div x19, x7, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x7, x7, -1            
    div x20, x8, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x8, x8, -1            
    div x21, x9, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x9, x9, -1            
    div x22, x10, x31           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x10, x10, -1          
    div x23, x11, x30           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x11, x11, -1          
    div x24, x12, x31           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x12, x12, -1          
    div x13, x1, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x1, x1, -1            
    div x14, x2, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x2, x2, -1            
    div x15, x3, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x3, x3, -1            
    div x16, x4, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x4, x4, -1            
    div x17, x5, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x5, x5, -1            
    div x18, x6, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x6, x6, -1            
    div x19, x7, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x7, x7, -1            
    div x20, x8, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x8, x8, -1            
    div x21, x9, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x9, x9, -1            
    div x22, x10, x31           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x10, x10, -1          
    div x23, x11, x30           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x11, x11, -1          
    div x24, x12, x31           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x12, x12, -1          
    div x13, x1, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x1, x1, -1            
    div x14, x2, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x2, x2, -1            
    div x15, x3, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x3, x3, -1            
    div x16, x4, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x4, x4, -1            
    div x17, x5, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x5, x5, -1            
    div x18, x6, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x6, x6, -1            
    div x19, x7, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x7, x7, -1            
    div x20, x8, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x8, x8, -1            
    div x21, x9, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x9, x9, -1            
    div x22, x10, x31           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x10, x10, -1          
    div x23, x11, x30           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x11, x11, -1          
    div x24, x12, x31           # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x12, x12, -1          
    div x13, x1, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x1, x1, -1            
    div x14, x2, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x2, x2, -1            
    div x15, x3, x30            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x3, x3, -1            
    div x16, x4, x31            # slow DIV, do not retire younger ops early
    add x25, x9, x10           
    xor x26, x11, x12          
    sub x27, x13, x14          
    ori x28, x28, 7            
    mul x24, x7, x8             # overlap MUL with DIV (if units available)
    addi x4, x4, -1            

# ========================================================================
# phase_07_div_edgecases
# DIV by zero, INT_MIN / -1 overflow, negative quotient truncation, x0 destination
# ========================================================================
phase_07_div_edgecases:
    addi x1, x0, 1             
    slli x1, x1, 31             # x1 = 0x80000000 (INT_MIN)
    addi x2, x0, -1            
    addi x3, x0, 0             
    addi x4, x0, -100          
    addi x5, x0, 7             
    addi x6, x0, 100           
    div x7, x1, x2              # INT_MIN / -1 = INT_MIN
    div x8, x1, x3              # negative / 0 = -1
    div x9, x6, x3              # positive / 0 = -1
    div x10, x3, x3             # 0 / 0 = -1
    div x11, x4, x5             # -100 / 7 = -14
    div x12, x6, x2             # 100 / -1 = -100
    div x13, x3, x5             # 0 / 7 = 0
    div x14, x5, x6             # 7 / 100 = 0
    div x15, x1, x30            # INT_MIN / 3 = -715827882
    div x0, x6, x5              # discard result; x0 must remain zero
    mul x16, x1, x2             # INT_MIN * -1 low 32 bits = INT_MIN
    mul x17, x5, x6             # 7 * 100 = 700
    mul x18, x3, x1             # 0 * INT_MIN = 0
    addi x19, x0, -1           
    srl x20, x1, x19            # shift amount uses low 5 bits (31)
    sra x21, x1, x19           
    slt x22, x1, x2            
    sltu x23, x1, x2           

# ========================================================================
# phase_08_ipc_independent
# High-ILP throughput window: largely independent adds/xors/or/and across 24 registers
# ========================================================================
phase_08_ipc_independent:
    addi x1, x0, -46           
    addi x2, x0, -29           
    addi x3, x0, -12           
    addi x4, x0, 5             
    addi x5, x0, 22            
    addi x6, x0, 39            
    addi x7, x0, 56            
    addi x8, x0, -54           
    addi x9, x0, -37           
    addi x10, x0, -20          
    addi x11, x0, -3           
    addi x12, x0, 14           
    addi x13, x0, 31           
    addi x14, x0, 48           
    addi x15, x0, -62          
    addi x16, x0, -45          
    addi x17, x0, -28          
    addi x18, x0, -11          
    addi x19, x0, 6            
    addi x20, x0, 23           
    addi x21, x0, 40           
    addi x22, x0, 57           
    addi x23, x0, -53          
    addi x24, x0, -36          
    addi x25, x0, -19          
    addi x26, x0, -2           
    addi x27, x0, 15           
    addi x28, x0, 32           
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         
    addi x1, x1, 1             
    xori x2, x2, 7             
    ori x3, x3, 16             
    andi x4, x4, 255           
    addi x5, x5, 1             
    xori x6, x6, 7             
    ori x7, x7, 16             
    andi x8, x8, 255           
    addi x9, x9, 1             
    xori x10, x10, 7           
    ori x11, x11, 16           
    andi x12, x12, 255         
    addi x13, x13, 1           
    xori x14, x14, 7           
    ori x15, x15, 16           
    andi x16, x16, 255         
    addi x17, x17, 1           
    xori x18, x18, 7           
    ori x19, x19, 16           
    andi x20, x20, 255         
    addi x21, x21, 1           
    xori x22, x22, 7           
    ori x23, x23, 16           
    andi x24, x24, 255         

# ========================================================================
# phase_09_ipc_mixed
# Mixed-issue window: independent ALU ops surrounding alternating MUL/DIV latency
# ========================================================================
phase_09_ipc_mixed:
    mul x25, x1, x13           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x13, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x1, x1, 1             
    xori x13, x13, 3           
    mul x25, x2, x14           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x14, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x2, x2, 1             
    xori x14, x14, 3           
    mul x25, x3, x15           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x15, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x3, x3, 1             
    xori x15, x15, 3           
    mul x25, x4, x16           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x16, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x4, x4, 1             
    xori x16, x16, 3           
    mul x25, x5, x17           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x17, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x5, x5, 1             
    xori x17, x17, 3           
    mul x25, x6, x18           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x18, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x6, x6, 1             
    xori x18, x18, 3           
    mul x25, x7, x19           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x19, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x7, x7, 1             
    xori x19, x19, 3           
    mul x25, x8, x20           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x20, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x8, x8, 1             
    xori x20, x20, 3           
    mul x25, x9, x21           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x21, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x9, x9, 1             
    xori x21, x21, 3           
    mul x25, x10, x22          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x22, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x10, x10, 1           
    xori x22, x22, 3           
    mul x25, x11, x23          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x23, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x11, x11, 1           
    xori x23, x23, 3           
    mul x25, x12, x24          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x24, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x12, x12, 1           
    xori x24, x24, 3           
    mul x25, x1, x13           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x13, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x1, x1, 1             
    xori x13, x13, 3           
    mul x25, x2, x14           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x14, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x2, x2, 1             
    xori x14, x14, 3           
    mul x25, x3, x15           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x15, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x3, x3, 1             
    xori x15, x15, 3           
    mul x25, x4, x16           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x16, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x4, x4, 1             
    xori x16, x16, 3           
    mul x25, x5, x17           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x17, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x5, x5, 1             
    xori x17, x17, 3           
    mul x25, x6, x18           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x18, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x6, x6, 1             
    xori x18, x18, 3           
    mul x25, x7, x19           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x19, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x7, x7, 1             
    xori x19, x19, 3           
    mul x25, x8, x20           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x20, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x8, x8, 1             
    xori x20, x20, 3           
    mul x25, x9, x21           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x21, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x9, x9, 1             
    xori x21, x21, 3           
    mul x25, x10, x22          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x22, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x10, x10, 1           
    xori x22, x22, 3           
    mul x25, x11, x23          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x23, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x11, x11, 1           
    xori x23, x23, 3           
    mul x25, x12, x24          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x24, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x12, x12, 1           
    xori x24, x24, 3           
    mul x25, x1, x13           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x13, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x1, x1, 1             
    xori x13, x13, 3           
    mul x25, x2, x14           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x14, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x2, x2, 1             
    xori x14, x14, 3           
    mul x25, x3, x15           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x15, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x3, x3, 1             
    xori x15, x15, 3           
    mul x25, x4, x16           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x16, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x4, x4, 1             
    xori x16, x16, 3           
    mul x25, x5, x17           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x17, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x5, x5, 1             
    xori x17, x17, 3           
    mul x25, x6, x18           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x18, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x6, x6, 1             
    xori x18, x18, 3           
    mul x25, x7, x19           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x19, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x7, x7, 1             
    xori x19, x19, 3           
    mul x25, x8, x20           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x20, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x8, x8, 1             
    xori x20, x20, 3           
    mul x25, x9, x21           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x21, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x9, x9, 1             
    xori x21, x21, 3           
    mul x25, x10, x22          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x22, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x10, x10, 1           
    xori x22, x22, 3           
    mul x25, x11, x23          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x23, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x11, x11, 1           
    xori x23, x23, 3           
    mul x25, x12, x24          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x24, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x12, x12, 1           
    xori x24, x24, 3           
    mul x25, x1, x13           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x13, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x1, x1, 1             
    xori x13, x13, 3           
    mul x25, x2, x14           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x14, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x2, x2, 1             
    xori x14, x14, 3           
    mul x25, x3, x15           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x15, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x3, x3, 1             
    xori x15, x15, 3           
    mul x25, x4, x16           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x16, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x4, x4, 1             
    xori x16, x16, 3           
    mul x25, x5, x17           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x17, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x5, x5, 1             
    xori x17, x17, 3           
    mul x25, x6, x18           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x18, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x6, x6, 1             
    xori x18, x18, 3           
    mul x25, x7, x19           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x19, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x7, x7, 1             
    xori x19, x19, 3           
    mul x25, x8, x20           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x20, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x8, x8, 1             
    xori x20, x20, 3           
    mul x25, x9, x21           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x21, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x9, x9, 1             
    xori x21, x21, 3           
    mul x25, x10, x22          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x22, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x10, x10, 1           
    xori x22, x22, 3           
    mul x25, x11, x23          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x23, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x11, x11, 1           
    xori x23, x23, 3           
    mul x25, x12, x24          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x24, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x12, x12, 1           
    xori x24, x24, 3           
    mul x25, x1, x13           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x13, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x1, x1, 1             
    xori x13, x13, 3           
    mul x25, x2, x14           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x14, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x2, x2, 1             
    xori x14, x14, 3           
    mul x25, x3, x15           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x15, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x3, x3, 1             
    xori x15, x15, 3           
    mul x25, x4, x16           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x16, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x4, x4, 1             
    xori x16, x16, 3           
    mul x25, x5, x17           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x17, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x5, x5, 1             
    xori x17, x17, 3           
    mul x25, x6, x18           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x18, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x6, x6, 1             
    xori x18, x18, 3           
    mul x25, x7, x19           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x19, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x7, x7, 1             
    xori x19, x19, 3           
    mul x25, x8, x20           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x20, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x8, x8, 1             
    xori x20, x20, 3           
    mul x25, x9, x21           
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x21, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x9, x9, 1             
    xori x21, x21, 3           
    mul x25, x10, x22          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x22, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x10, x10, 1           
    xori x22, x22, 3           
    mul x25, x11, x23          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x23, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x11, x11, 1           
    xori x23, x23, 3           
    mul x25, x12, x24          
    add x27, x2, x3            
    xor x28, x4, x5            
    div x26, x24, x30          
    or x27, x6, x7             
    and x28, x8, x9            
    addi x12, x12, 1           
    xori x24, x24, 3           

# ========================================================================
# phase_10_final_signatures
# Fixed end-of-test register signatures; inspect register state and RVFI commits
# ========================================================================
phase_10_final_signatures:
    addi x1, x0, -463           # final register signature
    addi x2, x0, -426           # final register signature
    addi x3, x0, -389           # final register signature
    addi x4, x0, -352           # final register signature
    addi x5, x0, -315           # final register signature
    addi x6, x0, -278           # final register signature
    addi x7, x0, -241           # final register signature
    addi x8, x0, -204           # final register signature
    addi x9, x0, -167           # final register signature
    addi x10, x0, -130          # final register signature
    addi x11, x0, -93           # final register signature
    addi x12, x0, -56           # final register signature
    addi x13, x0, -19           # final register signature
    addi x14, x0, 18            # final register signature
    addi x15, x0, 55            # final register signature
    addi x16, x0, 92            # final register signature
    addi x17, x0, 129           # final register signature
    addi x18, x0, 166           # final register signature
    addi x19, x0, 203           # final register signature
    addi x20, x0, 240           # final register signature
    addi x21, x0, 277           # final register signature
    addi x22, x0, 314           # final register signature
    addi x23, x0, 351           # final register signature
    addi x24, x0, 388           # final register signature
    addi x25, x0, 425           # final register signature
    addi x26, x0, 462           # final register signature
    addi x27, x0, 499           # final register signature
    addi x28, x0, -464          # final register signature
    mul x25, x1, x2             # final MUL check
    div x26, x3, x30            # final signed DIV check
    add x27, x25, x26           # dependent ADD after both long ops
    xor x28, x27, x31           # bitwise complement of x27

halt:
    slti x0, x0, -256        # simulator halt sentinel; exclude from IPC if not committed
