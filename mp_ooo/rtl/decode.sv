module decode 
    import rv32i_types::*;
(
    input logic         clk,
    input logic         rst,
    input logic         stall,
    input logic         flush,
    input logic [160:0] instr_queue_dout,
    input logic         instr_valid,

    output  instr_pkg     decode_pkg,

    output logic [4:0]  rs1_s,
    output logic [4:0]  rs2_s,
    output logic        is_jal, is_br
);

    logic [31:0] pc;
    logic [31:0] instr;
    logic [2:0]  funct3;
    logic [6:0]  funct7;
    logic [6:0]  opcode;
    logic [31:0] i_imm;
    logic [31:0] s_imm;
    logic [31:0] b_imm;
    logic [31:0] u_imm;
    logic [31:0] j_imm;
    logic [4:0]  rd_s;

    assign instr  = instr_queue_dout[31:0];
    assign funct3 = instr[14:12];
    assign funct7 = instr[31:25];
    assign opcode = instr[6:0];
    assign i_imm  = {{21{instr[31]}}, instr[30:20]};
    assign s_imm  = {{21{instr[31]}}, instr[30:25], instr[11:7]};
    assign b_imm  = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
    assign u_imm  = {instr[31:12], 12'h000};
    assign j_imm  = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
    assign rs1_s  = instr[19:15];
    assign rs2_s  = instr[24:20];
    assign rd_s   = instr[11:7];

    instr_pkg decode_pkg_next;

    assign pc    = instr_queue_dout[63:32];

    always_comb begin
        is_jal = 1'b0;
        decode_pkg_next = '0;
        decode_pkg_next.instr  = instr;
        decode_pkg_next.valid = instr_valid;
        decode_pkg_next.pc     = pc;
        decode_pkg_next.predicted_branch_taken  = instr_queue_dout[128];
        decode_pkg_next.predicted_branch_target = instr_queue_dout[160:129];
        decode_pkg_next.order  = instr_queue_dout[127:64];
        decode_pkg_next.rs1_s  = rs1_s;
        decode_pkg_next.rs2_s  = rs2_s;
        decode_pkg_next.uses_rs1 = '0;
        decode_pkg_next.uses_rs2 = '0;
        decode_pkg_next.i_imm  = i_imm;
        decode_pkg_next.s_imm  = s_imm;
        decode_pkg_next.b_imm  = b_imm;
        decode_pkg_next.u_imm  = u_imm;
        decode_pkg_next.j_imm  = j_imm;
        decode_pkg_next.funct3 = funct3;
        decode_pkg_next.funct7 = funct7;
        decode_pkg_next.opcode = opcode;
        decode_pkg_next.is_alu_operation = 1'b0;
        decode_pkg_next.is_memory_operation = 1'b0;
        decode_pkg_next.is_branch_operation = 1'b0;
        decode_pkg_next.is_mul = 1'b0;
        decode_pkg_next.is_div = 1'b0;
        

        unique case (opcode)
            op_b_lui: begin
                decode_pkg_next.regf_we = 1'b1;
                decode_pkg_next.a = u_imm;
                decode_pkg_next.op_ex = ex_lui;
                decode_pkg_next.rd_s   = rd_s;
                decode_pkg_next.rs1_s  = '0;
                decode_pkg_next.rs2_s  = '0;
                decode_pkg_next.renamed  = 1'b1;
                decode_pkg_next.is_alu_operation = 1'b1;
            end

            op_b_auipc: begin
                decode_pkg_next.regf_we = 1'b1;
                decode_pkg_next.a = pc;
                decode_pkg_next.b = u_imm;
                decode_pkg_next.op_ex = ex_auipc;
                decode_pkg_next.rd_s   = rd_s;
                decode_pkg_next.rs1_s  = '0;
                decode_pkg_next.rs2_s  = '0;
                decode_pkg_next.renamed  = 1'b1;
                decode_pkg_next.is_alu_operation = 1'b1;
            end

            op_b_jal: begin
                decode_pkg_next.regf_we = 1'b1;
                decode_pkg_next.a = pc;
                decode_pkg_next.b = j_imm;
                decode_pkg_next.op_ex = ex_jal;
                decode_pkg_next.rd_s   = rd_s;
                decode_pkg_next.rs1_s  = '0;
                decode_pkg_next.rs2_s  = '0;
                decode_pkg_next.renamed  = 1'b1;
                decode_pkg_next.is_alu_operation = 1'b1;
                decode_pkg_next.is_branch_operation = 1'b1;
                is_jal = 1'b1;
            end

            op_b_jalr: begin
                decode_pkg_next.regf_we = 1'b1;
                decode_pkg_next.b = i_imm;
                decode_pkg_next.rd_s   = rd_s;
                decode_pkg_next.uses_rs1 = 1'b1;
                decode_pkg_next.op_ex = ex_jalr;
                decode_pkg_next.rs2_s  = '0;
                decode_pkg_next.renamed  = 1'b1;
                decode_pkg_next.is_alu_operation = 1'b1;
                decode_pkg_next.is_branch_operation = 1'b1;
            end

            op_b_br: begin
                decode_pkg_next.cmpop = funct3;
                decode_pkg_next.op_ex = ex_branch;
                decode_pkg_next.rd_s = '0;
                decode_pkg_next.uses_rs1 = 1'b1;
                decode_pkg_next.uses_rs2 = 1'b1;
                decode_pkg_next.renamed  = 1'b0;
                decode_pkg_next.is_alu_operation = 1'b1;
                decode_pkg_next.is_branch_operation = 1'b1;
            end

            op_b_load: begin
                decode_pkg_next.b = i_imm;
                decode_pkg_next.regf_we = 1'b1;
                decode_pkg_next.is_load = 1'b1;
                decode_pkg_next.op_ex = ex_load;
                decode_pkg_next.rd_s   = rd_s;
                decode_pkg_next.uses_rs1 = 1'b1;
                decode_pkg_next.rs2_s  = '0;
                decode_pkg_next.renamed  = 1'b1;
                decode_pkg_next.is_memory_operation = 1'b1;

                unique case (funct3)

                    load_f3_lb, load_f3_lbu: begin
                        decode_pkg_next.mem_rmask = 4'b0001;
                    end

                    load_f3_lh, load_f3_lhu: begin
                        decode_pkg_next.mem_rmask = 4'b0011;
                    end

                    load_f3_lw: begin
                        decode_pkg_next.mem_rmask = 4'b1111;
                    end

                    default: begin
                        decode_pkg_next.mem_rmask = '0;
                    end

                endcase

            end

            op_b_store: begin
                decode_pkg_next.b = s_imm;
                decode_pkg_next.is_store = 1'b1;
                decode_pkg_next.op_ex = ex_store;
                decode_pkg_next.rd_s = '0;
                decode_pkg_next.uses_rs1 = 1'b1;
                decode_pkg_next.uses_rs2 = 1'b1;
                decode_pkg_next.renamed  = 1'b0;
                decode_pkg_next.is_memory_operation = 1'b1;
                unique case (funct3)

                    store_f3_sb: begin
                        decode_pkg_next.mem_wmask = 4'b0001;
                    end

                    store_f3_sh: begin
                        decode_pkg_next.mem_wmask = 4'b0011;
                    end

                    store_f3_sw: begin
                        decode_pkg_next.mem_wmask = 4'b1111;
                    end

                    default: begin
                        decode_pkg_next.mem_wmask = '0;
                    end

                endcase

            end

            op_b_imm: begin
                decode_pkg_next.op_ex = ex_alu;
                decode_pkg_next.b = i_imm;
                decode_pkg_next.rd_s   = rd_s;
                decode_pkg_next.regf_we = 1'b1;
                decode_pkg_next.rs2_s  = '0;
                decode_pkg_next.uses_rs1 = 1'b1;
                decode_pkg_next.renamed  = 1'b1;
                decode_pkg_next.is_alu_operation = 1'b1;

                unique case (funct3)

                    arith_f3_slt: begin
                        decode_pkg_next.cmpop  = branch_f3_blt;
                        decode_pkg_next.is_slt = 1'b1; 
                    end

                    arith_f3_sltu: begin
                        decode_pkg_next.cmpop  = branch_f3_bltu;
                        decode_pkg_next.is_slt = 1'b1; 
                    end

                    arith_f3_sr: begin
                        if (funct7[5])
                            decode_pkg_next.aluop = alu_op_sra;
                        else
                            decode_pkg_next.aluop = alu_op_srl;
                    end

                    default: begin
                        decode_pkg_next.aluop = funct3;
                    end

                endcase

            end

            op_b_reg: begin
                decode_pkg_next.op_ex = ex_alu;
                decode_pkg_next.rd_s   = rd_s;
                decode_pkg_next.regf_we = 1'b1;
                decode_pkg_next.uses_rs1 = 1'b1;
                decode_pkg_next.uses_rs2 = 1'b1;
                decode_pkg_next.renamed  = 1'b1;
                
                // decode mul/div
                if(funct7 == 7'b0000001) begin
                    if(funct3[2] == 1'b0) begin
                        decode_pkg_next.is_mul = 1'b1;
                    end
                    else begin
                        decode_pkg_next.is_div = 1'b1;
                    end
                end
                else begin
                    decode_pkg_next.is_alu_operation = 1'b1;
                    unique case (funct3)

                        arith_f3_slt: begin
                            decode_pkg_next.cmpop  = branch_f3_blt;
                            decode_pkg_next.is_slt = 1'b1; 
                        end

                        arith_f3_sltu: begin
                            decode_pkg_next.cmpop  = branch_f3_bltu;
                            decode_pkg_next.is_slt = 1'b1; 
                        end

                        arith_f3_sr: begin
                            if (funct7[5])
                                decode_pkg_next.aluop = alu_op_sra;
                            else
                                decode_pkg_next.aluop = alu_op_srl;
                        end

                        arith_f3_add: begin
                            if (funct7[5])
                                decode_pkg_next.aluop = alu_op_sub;
                            else
                                decode_pkg_next.aluop = alu_op_add;
                        end

                        default: begin
                            decode_pkg_next.aluop = funct3;
                        end

                    endcase
                end
            end
            default: begin
                decode_pkg_next.is_alu_operation = 1'b0;
            end

        endcase
    end

    always_ff @(posedge clk) begin
        if (rst || flush) begin
            decode_pkg <= '0;
        end
        else if (!stall) begin
            decode_pkg <= decode_pkg_next;
        end
    end

endmodule