package rv32i_types;

    typedef enum logic [6:0] {
        op_b_lui       = 7'b0110111, // load upper imm
        op_b_auipc     = 7'b0010111, // add upper imm to pc
        op_b_jal       = 7'b1101111, // jump and link
        op_b_jalr      = 7'b1100111, // jump and link reg
        op_b_br        = 7'b1100011, // branch
        op_b_load      = 7'b0000011, // load
        op_b_store     = 7'b0100011, // store
        op_b_imm       = 7'b0010011, // reg-imm arith
        op_b_reg       = 7'b0110011  // reg-reg arith
    } rv32i_opcode;

    typedef enum logic [2:0] {
        arith_f3_add   = 3'b000,
        arith_f3_sll   = 3'b001,
        arith_f3_slt   = 3'b010,
        arith_f3_sltu  = 3'b011,
        arith_f3_xor   = 3'b100,
        arith_f3_sr    = 3'b101,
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

    // 4 bits so we have room for slt and sltu
    typedef enum logic [3:0] {
        alu_op_add     = 4'b0000,
        alu_op_sll     = 4'b0001,
        alu_op_sra     = 4'b0010,
        alu_op_sub     = 4'b0011,
        alu_op_xor     = 4'b0100,
        alu_op_srl     = 4'b0101,
        alu_op_or      = 4'b0110,
        alu_op_and     = 4'b0111,
        alu_op_slt     = 4'b1000,
        alu_op_sltu    = 4'b1001
    } alu_ops;

    // mux selects
    typedef enum logic {
        rs1_out = 1'b0,
        pc_out  = 1'b1
    } alu_m1_sel_t;

    typedef enum logic {
        rs2_out        = 1'b0,
        imm_out        = 1'b1
    } alu_m2_sel_t;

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

    // pipeline stage structs

    // IF/ID stage reg
    typedef struct packed {
        logic [31:0]    pc;
        logic [31:0]    inst;
        logic [63:0]    order;
        logic           valid;
    } if_id_stage_reg_t;

    // ID/EX stage reg
    typedef struct packed {
        logic [31:0]    pc;
        logic [31:0]    inst;
        logic [63:0]    order;
        logic           valid;

        logic [4:0]     rs1_s, rs2_s, rd_s;
        logic [31:0]    rs1_v, rs2_v;
        logic [31:0]    imm;
        logic [2:0]     funct3;

        alu_m1_sel_t    alu_m1_sel;
        alu_m2_sel_t    alu_m2_sel;
        alu_ops         aluop;
        logic           regfile_we;

        logic           dmem_read;
        logic           dmem_write;

        // Control signals for branch & jump
        logic           is_branch;
        logic           is_jal;
        logic           is_jalr;
    } id_ex_stage_reg_t;

    // EX/MEM stage reg
    typedef struct packed {
        logic [31:0]    pc;
        logic [31:0]    next_pc;       // Actual next PC for branch/jump tracking
        logic [31:0]    inst;
        logic [63:0]    order;
        logic           valid;

        logic [4:0]     rs1_s, rs2_s, rd_s;
        logic [31:0]    rs1_v, rs2_v;
        logic [31:0]    alu_result;
        logic [2:0]     funct3;
        logic           regfile_we;

        logic           dmem_read;
        logic           dmem_write;
        logic [3:0]     dmem_rmask;
        logic [3:0]     dmem_wmask;
        logic [31:0]    dmem_wdata;
    } ex_mem_stage_reg_t;

    // MEM/WB stage reg
    typedef struct packed {
        logic [31:0]    pc;
        logic [31:0]    next_pc;       // Actual next PC passed to monitor_pc_wdata
        logic [31:0]    inst;
        logic [63:0]    order;
        logic           valid;

        logic [4:0]     rs1_s, rs2_s, rd_s;
        logic [31:0]    rs1_v, rs2_v;
        logic [31:0]    rd_wdata;
        logic           regfile_we;

        logic [31:0]    dmem_addr;
        logic [3:0]     dmem_rmask;
        logic [3:0]     dmem_wmask;
        logic [31:0]    dmem_rdata;
        logic [31:0]    dmem_wdata;
    } mem_wb_stage_reg_t;

endpackage : rv32i_types