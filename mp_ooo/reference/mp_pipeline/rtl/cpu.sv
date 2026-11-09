module cpu

import rv32i_types::*;

(

    input   logic           clk,

    input   logic           rst,



    output  logic   [31:0]  imem_addr,

    output  logic   [3:0]   imem_rmask,

    input   logic   [31:0]  imem_rdata,

    input   logic           imem_resp,



    output  logic   [31:0]  dmem_addr,

    output  logic   [3:0]   dmem_rmask,

    output  logic   [3:0]   dmem_wmask,

    input   logic   [31:0]  dmem_rdata,

    output  logic   [31:0]  dmem_wdata,

    input   logic           dmem_resp

);



    if_id_stage_reg_t  if_id_reg;

    id_ex_stage_reg_t  id_ex_reg;

    ex_mem_stage_reg_t ex_mem_reg;

    mem_wb_stage_reg_t mem_wb_reg;



    logic [31:0] fetch_pc_q;

    logic [63:0] commit_order_q;



    logic [31:0] regfile_q [0:31];



    // Control hazard signals

    logic        take_branch_ex;

    logic [31:0] branch_target_ex;



    // Load-use hazard detection signals

    logic        load_use_hazard;

    logic        rs1_used_d;

    logic        rs2_used_d;



    // Stall logic

    logic imem_stall;
    logic dmem_stall;
    logic pipeline_stall;

    // ------------------------------------------------------------
    // Data-memory request alignment
    //
    // memory_model.sv registers its request internally.
    //
    // Therefore, when a NEW memory instruction first reaches
    // EX/MEM, we must wait one cycle before accepting dmem_resp.
    //
    // Otherwise a response belonging to the previous memory
    // transaction can incorrectly be consumed by the new one.
    // ------------------------------------------------------------

    logic dmem_req_armed_q;
    logic dmem_request_active;

    assign dmem_request_active =
        ex_mem_reg.valid &&
        (ex_mem_reg.dmem_read || ex_mem_reg.dmem_write);

    assign imem_stall = !imem_resp;

    assign dmem_stall =
        dmem_request_active &&
        (!dmem_req_armed_q || !dmem_resp);

    assign pipeline_stall =
        imem_stall || dmem_stall;


    // ------------------------------------------------------------
    // Instruction memory interface

    // ------------------------------------------------------------



    always_comb begin

        if (rst) begin

            imem_addr  = 32'haaaaa000;

            imem_rmask = 4'b0000;

        end else begin

            imem_rmask = 4'b1111;

            if (take_branch_ex)

                imem_addr = branch_target_ex;

            else if (pipeline_stall || load_use_hazard)

                imem_addr = fetch_pc_q;

            else

                imem_addr = fetch_pc_q + 32'd4;

        end

    end



    // ------------------------------------------------------------

    // Data memory interface
    // ------------------------------------------------------------

    always_comb begin

        if (
            ex_mem_reg.valid &&
            (ex_mem_reg.dmem_read || ex_mem_reg.dmem_write)
        ) begin

            // Keep the request stable while EX/MEM is stalled.
            dmem_addr  = {ex_mem_reg.alu_result[31:2], 2'b00};
            dmem_rmask = ex_mem_reg.dmem_rmask;
            dmem_wmask = ex_mem_reg.dmem_wmask;
            dmem_wdata = ex_mem_reg.dmem_wdata;

        end else begin

            dmem_addr  = 32'b0;
            dmem_rmask = 4'b0000;
            dmem_wmask = 4'b0000;
            dmem_wdata = 32'b0;

        end

    end


    // ------------------------------------------------------------
    // Decode

    // ------------------------------------------------------------



    logic [6:0] opcode_d;

    logic [2:0] funct3_d;

    logic [6:0] funct7_d;



    logic [4:0] rs1_addr_d;

    logic [4:0] rs2_addr_d;

    logic [4:0] rd_addr_d;



    logic [31:0] rs1_data_d;

    logic [31:0] rs2_data_d;

    logic [31:0] imm_d;



    logic        decoded_valid_d;

    logic        decoded_regfile_we_d;

    logic        decoded_dmem_read_d;

    logic        decoded_dmem_write_d;

    logic        decoded_is_branch_d;

    logic        decoded_is_jal_d;

    logic        decoded_is_jalr_d;



    alu_m1_sel_t decoded_m1_sel_d;

    alu_m2_sel_t decoded_m2_sel_d;

    alu_ops      decoded_aluop_d;



    assign opcode_d = if_id_reg.inst[6:0];

    assign funct3_d = if_id_reg.inst[14:12];

    assign funct7_d = if_id_reg.inst[31:25];





    always_comb begin



        rs1_addr_d = 5'd0;

        rs2_addr_d = 5'd0;

        rd_addr_d  = if_id_reg.inst[11:7];



        imm_d = 32'b0;



        decoded_valid_d      = 1'b0;

        decoded_regfile_we_d = 1'b0;

        decoded_dmem_read_d  = 1'b0;

        decoded_dmem_write_d = 1'b0;

        decoded_is_branch_d  = 1'b0;

        decoded_is_jal_d     = 1'b0;

        decoded_is_jalr_d    = 1'b0;



        decoded_m1_sel_d = rs1_out;

        decoded_m2_sel_d = rs2_out;

        decoded_aluop_d  = alu_op_add;



        unique case (opcode_d)



            // LUI

            op_b_lui: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b1;



                rs1_addr_d = 5'd0;

                rs2_addr_d = 5'd0;



                decoded_m1_sel_d = rs1_out;

                decoded_m2_sel_d = imm_out;

                decoded_aluop_d  = alu_op_add;



                imm_d = {

                    if_id_reg.inst[31:12],

                    12'b0

                };

            end



            // AUIPC

            op_b_auipc: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b1;



                rs1_addr_d = 5'd0;

                rs2_addr_d = 5'd0;



                decoded_m1_sel_d = pc_out;

                decoded_m2_sel_d = imm_out;

                decoded_aluop_d  = alu_op_add;



                imm_d = {

                    if_id_reg.inst[31:12],

                    12'b0

                };

            end



            // JAL

            op_b_jal: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b1;

                decoded_is_jal_d     = 1'b1;



                rs1_addr_d = 5'd0;

                rs2_addr_d = 5'd0;



                imm_d = {

                    {12{if_id_reg.inst[31]}},

                    if_id_reg.inst[19:12],

                    if_id_reg.inst[20],

                    if_id_reg.inst[30:21],

                    1'b0

                };

            end



            // JALR

            op_b_jalr: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b1;

                decoded_is_jalr_d    = 1'b1;



                rs1_addr_d = if_id_reg.inst[19:15];

                rs2_addr_d = 5'd0;



                imm_d = {

                    {20{if_id_reg.inst[31]}},

                    if_id_reg.inst[31:20]

                };

            end



            // Branches

            op_b_br: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b0;

                decoded_is_branch_d  = 1'b1;



                rs1_addr_d = if_id_reg.inst[19:15];

                rs2_addr_d = if_id_reg.inst[24:20];



                imm_d = {

                    {20{if_id_reg.inst[31]}},

                    if_id_reg.inst[7],

                    if_id_reg.inst[30:25],

                    if_id_reg.inst[11:8],

                    1'b0

                };

            end



            // Load

            op_b_load: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b1;

                decoded_dmem_read_d  = 1'b1;



                rs1_addr_d = if_id_reg.inst[19:15];

                rs2_addr_d = 5'd0;



                decoded_m1_sel_d = rs1_out;

                decoded_m2_sel_d = imm_out;

                decoded_aluop_d  = alu_op_add;



                imm_d = {

                    {20{if_id_reg.inst[31]}},

                    if_id_reg.inst[31:20]

                };

            end



            // Store

            op_b_store: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b0;

                decoded_dmem_write_d = 1'b1;



                rs1_addr_d = if_id_reg.inst[19:15];

                rs2_addr_d = if_id_reg.inst[24:20];



                decoded_m1_sel_d = rs1_out;

                decoded_m2_sel_d = imm_out;

                decoded_aluop_d  = alu_op_add;



                imm_d = {

                    {20{if_id_reg.inst[31]}},

                    if_id_reg.inst[31:25],

                    if_id_reg.inst[11:7]

                };

            end



            // Immediate arithmetic

            op_b_imm: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b1;



                rs1_addr_d = if_id_reg.inst[19:15];

                rs2_addr_d = 5'd0;



                decoded_m1_sel_d = rs1_out;

                decoded_m2_sel_d = imm_out;



                imm_d = {

                    {20{if_id_reg.inst[31]}},

                    if_id_reg.inst[31:20]

                };



                unique case (funct3_d)

                    arith_f3_add: decoded_aluop_d = alu_op_add;

                    arith_f3_sll: begin

                        if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_sll;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_slt:  decoded_aluop_d = alu_op_slt;

                    arith_f3_sltu: decoded_aluop_d = alu_op_sltu;

                    arith_f3_xor:  decoded_aluop_d = alu_op_xor;

                    arith_f3_sr: begin

                        if (funct7_d == 7'b0100000)

                            decoded_aluop_d = alu_op_sra;

                        else if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_srl;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_or:  decoded_aluop_d = alu_op_or;

                    arith_f3_and: decoded_aluop_d = alu_op_and;

                    default: begin

                        decoded_valid_d      = 1'b0;

                        decoded_regfile_we_d = 1'b0;

                    end

                endcase

            end



            // Register-register arithmetic

            op_b_reg: begin

                decoded_valid_d      = 1'b1;

                decoded_regfile_we_d = 1'b1;



                rs1_addr_d = if_id_reg.inst[19:15];

                rs2_addr_d = if_id_reg.inst[24:20];



                decoded_m1_sel_d = rs1_out;

                decoded_m2_sel_d = rs2_out;



                unique case (funct3_d)

                    arith_f3_add: begin

                        if (funct7_d == 7'b0100000)

                            decoded_aluop_d = alu_op_sub;

                        else if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_add;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_sll: begin

                        if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_sll;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_slt: begin

                        if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_slt;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_sltu: begin

                        if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_sltu;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_xor: begin

                        if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_xor;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_sr: begin

                        if (funct7_d == 7'b0100000)

                            decoded_aluop_d = alu_op_sra;

                        else if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_srl;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_or: begin

                        if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_or;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    arith_f3_and: begin

                        if (funct7_d == 7'b0000000)

                            decoded_aluop_d = alu_op_and;

                        else begin

                            decoded_valid_d      = 1'b0;

                            decoded_regfile_we_d = 1'b0;

                        end

                    end

                    default: begin

                        decoded_valid_d      = 1'b0;

                        decoded_regfile_we_d = 1'b0;

                    end

                endcase

            end



            default: begin

                decoded_valid_d      = 1'b0;

                decoded_regfile_we_d = 1'b0;

            end



        endcase

    end





    // ------------------------------------------------------------

    // Load-Use Hazard Detection (Slide 12-13)

    // ------------------------------------------------------------



    always_comb begin

        unique case (opcode_d)

            op_b_reg, op_b_store, op_b_br: begin

                rs1_used_d = 1'b1;

                rs2_used_d = 1'b1;

            end

            op_b_imm, op_b_load, op_b_jalr: begin

                rs1_used_d = 1'b1;

                rs2_used_d = 1'b0;

            end

            default: begin

                rs1_used_d = 1'b0;

                rs2_used_d = 1'b0;

            end

        endcase



        load_use_hazard = 1'b0;

        if (id_ex_reg.valid && id_ex_reg.dmem_read && (id_ex_reg.rd_s != 5'd0)) begin

            if (if_id_reg.valid) begin

                if ((rs1_used_d && (rs1_addr_d == id_ex_reg.rd_s)) ||

                    (rs2_used_d && (rs2_addr_d == id_ex_reg.rd_s))) begin

                    load_use_hazard = 1'b1;

                end

            end

        end

    end





    // ------------------------------------------------------------

    // Register file reads (with WB-stage internal bypass)

    // ------------------------------------------------------------



    always_comb begin

        if (rs1_addr_d == 5'd0)

            rs1_data_d = 32'b0;

        else if (

            mem_wb_reg.valid &&

            mem_wb_reg.regfile_we &&

            (mem_wb_reg.rd_s != 5'd0) &&

            (mem_wb_reg.rd_s == rs1_addr_d)

        )

            rs1_data_d = mem_wb_reg.rd_wdata;

        else

            rs1_data_d = regfile_q[rs1_addr_d];



        if (rs2_addr_d == 5'd0)

            rs2_data_d = 32'b0;

        else if (

            mem_wb_reg.valid &&

            mem_wb_reg.regfile_we &&

            (mem_wb_reg.rd_s != 5'd0) &&

            (mem_wb_reg.rd_s == rs2_addr_d)

        )

            rs2_data_d = mem_wb_reg.rd_wdata;

        else

            rs2_data_d = regfile_q[rs2_addr_d];

    end





    // ------------------------------------------------------------

    // Memory stage data extraction (Mask-sanitized)

    // ------------------------------------------------------------



    logic [31:0] clean_dmem_rdata;

    logic [31:0] loaded_data;



    // 將未讀取的 Byte Lanes 淨化為 0，避免 'x 洩漏至暫存器與監控端

    assign clean_dmem_rdata = {

        ex_mem_reg.dmem_rmask[3] ? dmem_rdata[31:24] : 8'b0,

        ex_mem_reg.dmem_rmask[2] ? dmem_rdata[23:16] : 8'b0,

        ex_mem_reg.dmem_rmask[1] ? dmem_rdata[15:8]  : 8'b0,

        ex_mem_reg.dmem_rmask[0] ? dmem_rdata[7:0]   : 8'b0

    };



    always_comb begin

        loaded_data = 32'b0;

        if (ex_mem_reg.dmem_read) begin

            unique case (ex_mem_reg.funct3)

                load_f3_lb: begin

                    unique case (ex_mem_reg.alu_result[1:0])

                        2'b00: loaded_data = {{24{clean_dmem_rdata[7]}},  clean_dmem_rdata[7:0]};

                        2'b01: loaded_data = {{24{clean_dmem_rdata[15]}}, clean_dmem_rdata[15:8]};

                        2'b10: loaded_data = {{24{clean_dmem_rdata[23]}}, clean_dmem_rdata[23:16]};

                        2'b11: loaded_data = {{24{clean_dmem_rdata[31]}}, clean_dmem_rdata[31:24]};

                    endcase

                end

                load_f3_lbu: begin

                    unique case (ex_mem_reg.alu_result[1:0])

                        2'b00: loaded_data = {24'b0, clean_dmem_rdata[7:0]};

                        2'b01: loaded_data = {24'b0, clean_dmem_rdata[15:8]};

                        2'b10: loaded_data = {24'b0, clean_dmem_rdata[23:16]};

                        2'b11: loaded_data = {24'b0, clean_dmem_rdata[31:24]};

                    endcase

                end

                load_f3_lh: begin

                    if (ex_mem_reg.alu_result[1])

                        loaded_data = {{16{clean_dmem_rdata[31]}}, clean_dmem_rdata[31:16]};

                    else

                        loaded_data = {{16{clean_dmem_rdata[15]}}, clean_dmem_rdata[15:0]};

                end

                load_f3_lhu: begin

                    if (ex_mem_reg.alu_result[1])

                        loaded_data = {16'b0, clean_dmem_rdata[31:16]};

                    else

                        loaded_data = {16'b0, clean_dmem_rdata[15:0]};

                end

                load_f3_lw: begin

                    loaded_data = clean_dmem_rdata;

                end

                default: loaded_data = 32'b0;

            endcase

        end

    end





    // ------------------------------------------------------------

    // Execute: Forwarding Unit
    // ------------------------------------------------------------

    logic [31:0] fwd_rs1_v;
    logic [31:0] fwd_rs2_v;

    always_comb begin

        // RS1
        if (
            ex_mem_reg.valid &&
            ex_mem_reg.regfile_we &&
            !ex_mem_reg.dmem_read &&
            (ex_mem_reg.rd_s != 5'd0) &&
            (ex_mem_reg.rd_s == id_ex_reg.rs1_s)
        ) begin

            fwd_rs1_v = ex_mem_reg.alu_result;

        end else if (
            mem_wb_reg.valid &&
            mem_wb_reg.regfile_we &&
            (mem_wb_reg.rd_s != 5'd0) &&
            (mem_wb_reg.rd_s == id_ex_reg.rs1_s)
        ) begin

            fwd_rs1_v = mem_wb_reg.rd_wdata;

        end else begin

            fwd_rs1_v = id_ex_reg.rs1_v;

        end


        // RS2
        if (
            ex_mem_reg.valid &&
            ex_mem_reg.regfile_we &&
            !ex_mem_reg.dmem_read &&
            (ex_mem_reg.rd_s != 5'd0) &&
            (ex_mem_reg.rd_s == id_ex_reg.rs2_s)
        ) begin

            fwd_rs2_v = ex_mem_reg.alu_result;

        end else if (
            mem_wb_reg.valid &&
            mem_wb_reg.regfile_we &&
            (mem_wb_reg.rd_s != 5'd0) &&
            (mem_wb_reg.rd_s == id_ex_reg.rs2_s)
        ) begin

            fwd_rs2_v = mem_wb_reg.rd_wdata;

        end else begin

            fwd_rs2_v = id_ex_reg.rs2_v;

        end

    end


    // ------------------------------------------------------------
    // Execute: Branch & Jump Evaluation

    // ------------------------------------------------------------



    logic branch_cond_met;

    logic [31:0] next_pc_ex;



    always_comb begin

        branch_cond_met = 1'b0;

        if (id_ex_reg.valid && id_ex_reg.is_branch) begin

            unique case (id_ex_reg.funct3)

                branch_f3_beq:  branch_cond_met = (fwd_rs1_v == fwd_rs2_v);

                branch_f3_bne:  branch_cond_met = (fwd_rs1_v != fwd_rs2_v);

                branch_f3_blt:  branch_cond_met = ($signed(fwd_rs1_v) < $signed(fwd_rs2_v));

                branch_f3_bge:  branch_cond_met = ($signed(fwd_rs1_v) >= $signed(fwd_rs2_v));

                branch_f3_bltu: branch_cond_met = (fwd_rs1_v < fwd_rs2_v);

                branch_f3_bgeu: branch_cond_met = (fwd_rs1_v >= fwd_rs2_v);

                default:        branch_cond_met = 1'b0;

            endcase

        end



        take_branch_ex = id_ex_reg.valid && (branch_cond_met || id_ex_reg.is_jal || id_ex_reg.is_jalr);



        if (id_ex_reg.is_jalr) begin

            branch_target_ex = (fwd_rs1_v + id_ex_reg.imm) & ~32'd1;

        end else begin

            branch_target_ex = id_ex_reg.pc + id_ex_reg.imm;

        end



        next_pc_ex = take_branch_ex ? branch_target_ex : (id_ex_reg.pc + 32'd4);

    end





    // ------------------------------------------------------------

    // Execute: ALU Operation

    // ------------------------------------------------------------



    logic [31:0] alu_a_d;

    logic [31:0] alu_b_d;

    logic [31:0] alu_result_d;



    logic [31:0] mem_calc_addr;

    logic [3:0]  calc_rmask;

    logic [3:0]  calc_wmask;

    logic [31:0] calc_wdata;



    always_comb begin



        if (id_ex_reg.alu_m1_sel == pc_out)

            alu_a_d = id_ex_reg.pc;

        else

            alu_a_d = fwd_rs1_v;



        if (id_ex_reg.alu_m2_sel == imm_out)

            alu_b_d = id_ex_reg.imm;

        else

            alu_b_d = fwd_rs2_v;



        unique case (id_ex_reg.aluop)

            alu_op_add: begin

                alu_result_d = alu_a_d + alu_b_d;

            end

            alu_op_sub: begin

                alu_result_d = alu_a_d - alu_b_d;

            end

            alu_op_sll: begin

                alu_result_d = alu_a_d << alu_b_d[4:0];

            end

            alu_op_srl: begin

                alu_result_d = alu_a_d >> alu_b_d[4:0];

            end

            alu_op_sra: begin

                alu_result_d = $unsigned($signed(alu_a_d) >>> alu_b_d[4:0]);

            end

            alu_op_xor: begin

                alu_result_d = alu_a_d ^ alu_b_d;

            end

            alu_op_or: begin

                alu_result_d = alu_a_d | alu_b_d;

            end

            alu_op_and: begin

                alu_result_d = alu_a_d & alu_b_d;

            end

            alu_op_slt: begin

                if ($signed(alu_a_d) < $signed(alu_b_d))

                    alu_result_d = 32'd1;

                else

                    alu_result_d = 32'd0;

            end

            alu_op_sltu: begin

                if (alu_a_d < alu_b_d)

                    alu_result_d = 32'd1;

                else

                    alu_result_d = 32'd0;

            end

            default: begin

                alu_result_d = 32'b0;

            end

        endcase



        // LUI override

        if (id_ex_reg.inst[6:0] == op_b_lui)

            alu_result_d = id_ex_reg.imm;



        // JAL / JALR link destination override (rd = PC + 4)

        if (id_ex_reg.is_jal || id_ex_reg.is_jalr)

            alu_result_d = id_ex_reg.pc + 32'd4;



        // Address alignment and mask generation for memory

        mem_calc_addr = {alu_result_d[31:2], 2'b00};

        calc_rmask    = 4'b0000;

        calc_wmask    = 4'b0000;

        calc_wdata    = 32'b0;



        if (id_ex_reg.valid && id_ex_reg.dmem_read) begin

            unique case (id_ex_reg.funct3)

                load_f3_lb, load_f3_lbu: begin

                    case (alu_result_d[1:0])

                        2'b00: calc_rmask = 4'b0001;

                        2'b01: calc_rmask = 4'b0010;

                        2'b10: calc_rmask = 4'b0100;

                        2'b11: calc_rmask = 4'b1000;

                        default: calc_rmask = 4'b0000;

                    endcase

                end

                load_f3_lh, load_f3_lhu: begin

                    case (alu_result_d[1])

                        1'b0: calc_rmask = 4'b0011;

                        1'b1: calc_rmask = 4'b1100;

                        default: calc_rmask = 4'b0000;

                    endcase

                end

                load_f3_lw: begin

                    calc_rmask = 4'b1111;

                end

                default: calc_rmask = 4'b0000;

            endcase

        end



        if (id_ex_reg.valid && id_ex_reg.dmem_write) begin

            unique case (id_ex_reg.funct3)

                store_f3_sb: begin

                    case (alu_result_d[1:0])

                        2'b00: begin

                            calc_wmask = 4'b0001;

                            calc_wdata = {24'b0, fwd_rs2_v[7:0]};

                        end

                        2'b01: begin

                            calc_wmask = 4'b0010;

                            calc_wdata = {16'b0, fwd_rs2_v[7:0], 8'b0};

                        end

                        2'b10: begin

                            calc_wmask = 4'b0100;

                            calc_wdata = {8'b0, fwd_rs2_v[7:0], 16'b0};

                        end

                        2'b11: begin

                            calc_wmask = 4'b1000;

                            calc_wdata = {fwd_rs2_v[7:0], 24'b0};

                        end

                        default: begin

                            calc_wmask = 4'b0000;

                            calc_wdata = 32'b0;

                        end

                    endcase

                end

                store_f3_sh: begin

                    case (alu_result_d[1])

                        1'b0: begin

                            calc_wmask = 4'b0011;

                            calc_wdata = {16'b0, fwd_rs2_v[15:0]};

                        end

                        1'b1: begin

                            calc_wmask = 4'b1100;

                            calc_wdata = {fwd_rs2_v[15:0], 16'b0};

                        end

                        default: begin

                            calc_wmask = 4'b0000;

                            calc_wdata = 32'b0;

                        end

                    endcase

                end

                store_f3_sw: begin

                    calc_wmask = 4'b1111;

                    calc_wdata = fwd_rs2_v;

                end

                default: begin

                    calc_wmask = 4'b0000;

                    calc_wdata = 32'b0;

                end

            endcase

        end



    end





// ------------------------------------------------------------
    // Data-memory request alignment register
    // ------------------------------------------------------------

    always_ff @(posedge clk) begin

        if (rst) begin

            dmem_req_armed_q <= 1'b0;

        end else begin

            // Pipeline advanced:
            // EX/MEM will contain a new instruction after this edge.
            // Its memory request has NOT yet spent a full cycle at
            // the input of memory_model.
            if (!pipeline_stall) begin

                dmem_req_armed_q <= 1'b0;

            end

            // Current EX/MEM memory request has now been presented
            // to memory_model for one full cycle.
            else if (
                dmem_request_active &&
                !dmem_req_armed_q
            ) begin

                dmem_req_armed_q <= 1'b1;

            end

            // No active memory operation.
            else if (!dmem_request_active) begin

                dmem_req_armed_q <= 1'b0;

            end

        end

    end


    // ------------------------------------------------------------
    // Pipeline registers

// ------------------------------------------------------------



always_ff @(posedge clk) begin



        if (rst) begin

            fetch_pc_q     <= 32'haaaaa000;

            commit_order_q <= 64'd0;



            if_id_reg      <= '0;

            id_ex_reg      <= '0;

            ex_mem_reg     <= '0;

            mem_wb_reg     <= '0;



            for (integer i = 0; i < 32; i++) begin

                regfile_q[i] <= 32'b0;

            end

        end



        else if (!pipeline_stall) begin



            // --------------------

            // Write back & Commit Order

            // --------------------

            if (mem_wb_reg.valid) begin

                if (mem_wb_reg.regfile_we && (mem_wb_reg.rd_s != 5'd0)) begin

                    regfile_q[mem_wb_reg.rd_s] <= mem_wb_reg.rd_wdata;

                end

                commit_order_q <= commit_order_q + 64'd1;

            end



            // --------------------

            // Fetch (PC Update) & IF -> ID

            // --------------------

            if (take_branch_ex) begin

                // 分支或跳躍成立：清空 IF/ID（丟棄錯誤路徑指令），更新 fetch_pc_q 至目標位址

                if_id_reg   <= '0;

                fetch_pc_q  <= branch_target_ex;

            end else if (load_use_hazard) begin

                // Load-use 冒險：凍結 Fetch PC 與 IF/ID

                fetch_pc_q  <= fetch_pc_q;

                if_id_reg   <= if_id_reg;

            end else begin

                // 正常流水取指

                if_id_reg.pc    <= fetch_pc_q;

                if_id_reg.inst  <= imem_rdata;

                if_id_reg.order <= 64'd0;

                if_id_reg.valid <= 1'b1;



                fetch_pc_q      <= fetch_pc_q + 32'd4;

            end



            // --------------------

            // ID -> EX

            // --------------------

            if (take_branch_ex || load_use_hazard) begin

                // Inject bubble (NOP) on control hazard or load-use stall

                id_ex_reg <= '0;

            end else begin

                id_ex_reg.pc         <= if_id_reg.pc;

                id_ex_reg.inst       <= if_id_reg.inst;

                id_ex_reg.order      <= 64'd0;

                id_ex_reg.valid      <= if_id_reg.valid && decoded_valid_d;



                id_ex_reg.rs1_s      <= rs1_addr_d;

                id_ex_reg.rs2_s      <= rs2_addr_d;

                id_ex_reg.rd_s       <= rd_addr_d;



                id_ex_reg.rs1_v      <= rs1_data_d;

                id_ex_reg.rs2_v      <= rs2_data_d;

                id_ex_reg.imm        <= imm_d;

                id_ex_reg.funct3     <= funct3_d;



                id_ex_reg.alu_m1_sel <= decoded_m1_sel_d;

                id_ex_reg.alu_m2_sel <= decoded_m2_sel_d;

                id_ex_reg.aluop      <= decoded_aluop_d;

                id_ex_reg.regfile_we <= decoded_regfile_we_d;



                id_ex_reg.dmem_read  <= decoded_dmem_read_d;

                id_ex_reg.dmem_write <= decoded_dmem_write_d;



                id_ex_reg.is_branch  <= decoded_is_branch_d;

                id_ex_reg.is_jal     <= decoded_is_jal_d;

                id_ex_reg.is_jalr    <= decoded_is_jalr_d;

            end



            // --------------------

            // EX -> MEM

            // --------------------

            ex_mem_reg.pc         <= id_ex_reg.pc;

            ex_mem_reg.next_pc    <= next_pc_ex;

            ex_mem_reg.inst       <= id_ex_reg.inst;

            ex_mem_reg.order      <= 64'd0;

            ex_mem_reg.valid      <= id_ex_reg.valid;



            ex_mem_reg.rs1_s      <= id_ex_reg.rs1_s;

            ex_mem_reg.rs2_s      <= id_ex_reg.rs2_s;

            ex_mem_reg.rd_s       <= id_ex_reg.rd_s;



            // Log forward values for precise RVFI reporting

            ex_mem_reg.rs1_v      <= fwd_rs1_v;

            ex_mem_reg.rs2_v      <= fwd_rs2_v;



            ex_mem_reg.alu_result <= alu_result_d;

            ex_mem_reg.funct3     <= id_ex_reg.funct3;

            ex_mem_reg.regfile_we <= id_ex_reg.regfile_we;



            ex_mem_reg.dmem_read  <= id_ex_reg.dmem_read;

            ex_mem_reg.dmem_write <= id_ex_reg.dmem_write;

            ex_mem_reg.dmem_rmask <= calc_rmask;

            ex_mem_reg.dmem_wmask <= calc_wmask;

            ex_mem_reg.dmem_wdata <= calc_wdata;



            // --------------------

            // MEM -> WB

            // --------------------

            mem_wb_reg.pc         <= ex_mem_reg.pc;

            mem_wb_reg.next_pc    <= ex_mem_reg.next_pc;

            mem_wb_reg.inst       <= ex_mem_reg.inst;

            mem_wb_reg.order      <= 64'd0;

            mem_wb_reg.valid      <= ex_mem_reg.valid;



            mem_wb_reg.rs1_s      <= ex_mem_reg.rs1_s;

            mem_wb_reg.rs2_s      <= ex_mem_reg.rs2_s;

            mem_wb_reg.rd_s       <= ex_mem_reg.rd_s;



            mem_wb_reg.rs1_v      <= ex_mem_reg.rs1_v;

            mem_wb_reg.rs2_v      <= ex_mem_reg.rs2_v;



            mem_wb_reg.rd_wdata   <= ex_mem_reg.dmem_read ? loaded_data : ex_mem_reg.alu_result;

            mem_wb_reg.regfile_we <= ex_mem_reg.regfile_we;



            mem_wb_reg.dmem_addr  <= {ex_mem_reg.alu_result[31:2], 2'b00};

            mem_wb_reg.dmem_rmask <= ex_mem_reg.dmem_rmask;

            mem_wb_reg.dmem_wmask <= ex_mem_reg.dmem_wmask;

            mem_wb_reg.dmem_rdata <= clean_dmem_rdata;

            mem_wb_reg.dmem_wdata <= ex_mem_reg.dmem_wdata;



        end

    end





    // ------------------------------------------------------------

    // RVFI monitor

    // ------------------------------------------------------------



    logic           monitor_valid;

    logic   [63:0]  monitor_order;

    logic   [31:0]  monitor_inst;



    logic   [4:0]   monitor_rs1_addr;

    logic   [4:0]   monitor_rs2_addr;



    logic   [31:0]  monitor_rs1_rdata;

    logic   [31:0]  monitor_rs2_rdata;



    logic           monitor_regf_we;



    logic   [4:0]   monitor_rd_addr;

    logic   [31:0]  monitor_rd_wdata;



    logic   [31:0]  monitor_pc_rdata;

    logic   [31:0]  monitor_pc_wdata;



    logic   [31:0]  monitor_mem_addr;

    logic   [3:0]   monitor_mem_rmask;

    logic   [3:0]   monitor_mem_wmask;

    logic   [31:0]  monitor_mem_rdata;

    logic   [31:0]  monitor_mem_wdata;



    assign monitor_valid = !pipeline_stall && mem_wb_reg.valid;

    assign monitor_order = commit_order_q;

    assign monitor_inst  = mem_wb_reg.inst;



    assign monitor_rs1_addr  = mem_wb_reg.rs1_s;

    assign monitor_rs2_addr  = mem_wb_reg.rs2_s;

    assign monitor_rs1_rdata = mem_wb_reg.rs1_v;

    assign monitor_rs2_rdata = mem_wb_reg.rs2_v;



    assign monitor_regf_we   = monitor_valid && mem_wb_reg.regfile_we && (mem_wb_reg.rd_s != 5'd0);

    assign monitor_rd_addr   = monitor_regf_we ? mem_wb_reg.rd_s : 5'd0;

    assign monitor_rd_wdata  = monitor_regf_we ? mem_wb_reg.rd_wdata : 32'b0;



    assign monitor_pc_rdata  = mem_wb_reg.pc;

    assign monitor_pc_wdata  = mem_wb_reg.next_pc;



    assign monitor_mem_addr  = mem_wb_reg.dmem_addr;

    assign monitor_mem_rmask = mem_wb_reg.dmem_rmask;

    assign monitor_mem_wmask = mem_wb_reg.dmem_wmask;

    assign monitor_mem_rdata = mem_wb_reg.dmem_rdata;

    assign monitor_mem_wdata = mem_wb_reg.dmem_wdata;





    

    endmodule : cpu