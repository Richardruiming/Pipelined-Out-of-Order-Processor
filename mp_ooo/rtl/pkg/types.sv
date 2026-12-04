package rv32i_types;

typedef enum logic {
    rs1_out = 1'b0,
    pc_out  = 1'b1
} alu_m1_sel_t;

typedef enum logic [2:0] {
    ex_alu,
    ex_branch,
    ex_load,
    ex_store,
    ex_jal,
    ex_jalr,
    ex_lui,
    ex_auipc
} operation;

typedef enum logic [1:0] {
    IDLE,
    RUNNING,
    RESULT
} mul_div_state_t;

typedef struct packed {
    logic [31:0] instr;
    logic [31:0] pc;
    logic [63:0] order;
    logic        valid; 
    
    logic [4:0]  rs1_s;
    logic [4:0]  rs2_s;
    logic [4:0]  rd_s;
    logic [31:0] rs1_v;
    logic [31:0] rs2_v;
    logic        uses_rs1; // collect info on if we use rs1 or 2 for rename
    logic        uses_rs2;
    logic        renamed;
    logic [5:0]  prs_1; // physical register indices
    logic [5:0]  prs_2;
    logic [5:0]  prd; // physical reg destination
    logic [3:0]  rob_idx; // index to wb in ROB
    logic        prs1_ready; // indicates if operands are ready 
    logic        prs2_ready;

    logic [6:0] opcode;

    // logic        rs1_uses_prf; // need these signals to distingush if operands are from rrf or prf
    // logic        rs2_uses_prf;

    logic [31:0] i_imm;
    logic [31:0] s_imm;
    logic [31:0] b_imm;
    logic [31:0] u_imm;
    logic [31:0] j_imm;

    logic [31:0] a;
    logic [31:0] b;
    logic [31:0] aluout;

    logic [2:0]  aluop;
    logic [2:0]  cmpop;
    logic [2:0]  funct3;
    logic [6:0]  funct7;

    operation    op_ex;

    logic        regf_we;
    logic        is_store;
    logic        is_load;
    logic        is_slt; 
    logic        br_en;

    logic [3:0]  mem_rmask;
    logic [3:0]  mem_wmask;

    logic [31:0] branch_target;
    logic [31:0] pc_wdata; 
    logic [31:0] mem_wdata;
    logic [31:0] mem_rdata;
    logic [31:0] mem_addr;
    logic [31:0] mem_data;
    logic        mem_to_reg;

    // these logic determine which reservation the instruction is going to, or branch
    logic        is_alu_operation;
    logic        is_memory_operation;
    logic        is_branch_operation;  

    // for multiplication and division
    logic        is_mul;
    logic        is_div;

    logic        branch_taken, predicted_branch_taken;
    logic [31:0] predicted_branch_target;
    logic [63:0] branch_order;

    logic [5:0]  predicted_branch_idx;
    
} instr_pkg;

typedef struct packed { // entries into ROB
    
    logic valid;
    logic complete;

    logic [31:0] pc;
    logic [4:0]  rd_addr;
    logic [5:0]  rd_paddr;

    logic regf_we;
    logic branch_taken;
    logic [31:0] branch_target;
    logic [63:0] branch_order;
    logic        predicted_branch_taken;
    logic [31:0] predicted_branch_target;
    logic [5:0]  predicted_branch_idx;
    operation op_type;

    logic [31:0] instr;
    logic [4:0]  rs1_s;
    logic [4:0]  rs2_s;
    logic [31:0] rs1_v;
    logic [31:0] rs2_v;
    logic [31:0] rd_wdata;
    logic [31:0] pc_wdata;
    logic [31:0] mem_addr;
    logic [3:0]  mem_rmask;
    logic [3:0]  mem_wmask;
    logic [31:0] mem_rdata;
    logic [31:0] mem_wdata;

} rob_entry;

typedef struct packed { // entries into Register Alias Table
    
    // logic valid;
    // logic renamed;

    logic [5:0]  paddr;
    // logic [31:0] value;

} RAT_entry;

typedef enum logic [6:0] {
    op_b_lui       = 7'b0110111, // load upper immediate (U type)
    op_b_auipc     = 7'b0010111, // add upper immediate PC (U type)
    op_b_jal       = 7'b1101111, // jump and link (J type)
    op_b_jalr      = 7'b1100111, // jump and link register (I type)
    op_b_br        = 7'b1100011, // branch (B type)
    op_b_load      = 7'b0000011, // load (I type)
    op_b_store     = 7'b0100011, // store (S type)
    op_b_imm       = 7'b0010011, // arith ops with register/immediate operands (I type)
    op_b_reg       = 7'b0110011  // arith ops with register operands (R type)
} rv32i_opcode;

typedef enum logic [2:0] {
    arith_f3_add   = 3'b000, // check logic 30 for sub if op_reg op
    arith_f3_sll   = 3'b001,
    arith_f3_slt   = 3'b010,
    arith_f3_sltu  = 3'b011,
    arith_f3_xor   = 3'b100,
    arith_f3_sr    = 3'b101, // check logic 30 for logical/arithmetic
    arith_f3_or    = 3'b110,
    arith_f3_and   = 3'b111
} arith_f3_t;

typedef enum logic [2:0] {
    load_f3_lb     = 3'b000,
    load_f3_lh     = 3'b001,
    load_f3_lw     = 3'b010,
    load_f3_lbu    = 3'b100,
    load_f3_lhu    = 3'b101
} load_f3_t;

typedef enum logic [2:0] {
    store_f3_sb    = 3'b000,
    store_f3_sh    = 3'b001,
    store_f3_sw    = 3'b010
} store_f3_t;

typedef enum logic [2:0] {
    branch_f3_beq  = 3'b000,
    branch_f3_bne  = 3'b001,
    branch_f3_blt  = 3'b100,
    branch_f3_bge  = 3'b101,
    branch_f3_bltu = 3'b110,
    branch_f3_bgeu = 3'b111
} branch_f3_t;

typedef enum logic [2:0] {
    alu_op_add     = 3'b000,
    alu_op_sll     = 3'b001,
    alu_op_sra     = 3'b010,
    alu_op_sub     = 3'b011,
    alu_op_xor     = 3'b100,
    alu_op_srl     = 3'b101,
    alu_op_or      = 3'b110,
    alu_op_and     = 3'b111
} alu_ops;

typedef union packed {
    logic [31:0] word;

    struct packed {
        logic [11:0] i_imm;
        logic [4:0]  rs1;
        logic [2:0]  funct3;
        logic [4:0]  rd;
        rv32i_opcode opcode;
    } i_type;

    struct packed {
        logic [6:0]  funct7;
        logic [4:0]  rs2;
        logic [4:0]  rs1;
        logic [2:0]  funct3;
        logic [4:0]  rd;
        rv32i_opcode opcode;
    } r_type;

    struct packed {
        logic [11:5] imm_s_top;
        logic [4:0]  rs2;
        logic [4:0]  rs1;
        logic [2:0]  funct3;
        logic [4:0]  imm_s_bot;
        rv32i_opcode opcode;
    } s_type;

    struct packed {
        logic [31:12] imm;
        logic [4:0]   rd;
        rv32i_opcode  opcode;
    } u_type;

} instr_t;

    // add your types in this file if needed.

endpackage : rv32i_types
