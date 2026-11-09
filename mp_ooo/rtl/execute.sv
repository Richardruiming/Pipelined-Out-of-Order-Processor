module execute 
    import rv32i_types::*;
(
    input logic         clk, rst, flush, stall,
    input logic         instr_out_valid, // this comes from reservation station, meaning that the input instr is value
    input instr_pkg     input_pkg,
    output instr_pkg    execute_pkg,
    output logic        branch_taken,
    output logic [31:0] branch_target,
    output logic [63:0] branch_order
);

    logic [31:0] aluout;
    logic [31:0] instr;
    logic [31:0] ex_result;
    logic [31:0] next_pc;
    logic        br_en;

    logic [31:0] alu_a, alu_b;

    // // RV32M (mul/div/rem): opcode OP with funct7 = 0000001
    // logic               is_m;
    // logic [31:0]        m_result;
    // logic signed [63:0] mul_ss, mul_su;
    // logic        [63:0] mul_uu;

    assign branch_order = input_pkg.order;
    
    logic signed   [31:0] as;
    logic signed   [31:0] bs;
    logic unsigned [31:0] au;
    logic unsigned [31:0] bu;

    // we can't use input_pkg.a and b, use rs1_v and rs2_v
    always_comb begin
        alu_a = input_pkg.rs1_v;
        alu_b = input_pkg.rs2_v;

        if(input_pkg.opcode == op_b_imm) begin // imm
            alu_b = input_pkg.i_imm;
        end
    end

    assign as =   signed'(alu_a);
    assign bs =   signed'(alu_b);
    assign au = unsigned'(alu_a);
    assign bu = unsigned'(alu_b);

    // assign is_m = (input_pkg.opcode == op_b_reg) && (input_pkg.funct7 == 7'b0000001);

    // assign mul_ss = signed'({{32{alu_a[31]}}, alu_a}) * signed'({{32{alu_b[31]}}, alu_b});
    // assign mul_su = signed'({{32{alu_a[31]}}, alu_a}) * signed'({32'b0, alu_b});
    // assign mul_uu = {32'b0, alu_a} * {32'b0, alu_b};

    // always_comb begin
    //     unique case (input_pkg.funct3)
    //         3'b000: m_result = mul_ss[31:0];                    
    //         3'b001: m_result = mul_ss[63:32];                   
    //         3'b010: m_result = mul_su[63:32];                   
    //         3'b011: m_result = mul_uu[63:32];                   
    //         3'b100: begin
    //             if (alu_b == 32'd0) m_result = 32'hffffffff;
    //             else if (alu_a == 32'h80000000 && alu_b == 32'hffffffff) m_result = 32'h80000000;
    //             else m_result = 32'(as / bs);
    //         end
    //         3'b101: m_result = (alu_b == 32'd0) ? 32'hffffffff : (au / bu); 
    //         3'b110: begin
    //             if (alu_b == 32'd0) m_result = alu_a;
    //             else if (alu_a == 32'h80000000 && alu_b == 32'hffffffff) m_result = 32'd0;
    //             else m_result = 32'(as % bs);
    //         end
    //         3'b111: m_result = (alu_b == 32'd0) ? alu_a : (au % bu);
    //         default: m_result = '0;
    //     endcase
    // end

    always_comb begin 
        unique case (input_pkg.aluop)
            alu_op_add: aluout = au +   bu;
            alu_op_sll: aluout = au <<  bu[4:0];
            alu_op_sra: aluout = unsigned'(as >>> bu[4:0]); 
            alu_op_sub: aluout = au -   bu;
            alu_op_xor: aluout = au ^   bu;
            alu_op_srl: aluout = au >>  bu[4:0]; 
            alu_op_or : aluout = au |   bu;
            alu_op_and: aluout = au &   bu;
            default   : aluout = 'x;
        endcase
    end

    always_comb begin 
        unique case (input_pkg.cmpop)
            branch_f3_beq : br_en = (au == bu);
            branch_f3_bne : br_en = (au != bu);
            branch_f3_blt : br_en = (as <  bs);
            branch_f3_bge : br_en = (as >=  bs);
            branch_f3_bltu: br_en = (au <  bu);
            branch_f3_bgeu: br_en = (au >=  bu);
            default       : br_en = 1'bx;
        endcase
    end

    always_comb begin
        ex_result    = '0;
        branch_target = '0;
        branch_taken  = 1'b0;

        unique case (input_pkg.op_ex)
            ex_alu: begin
                ex_result = input_pkg.is_slt ? {31'b0, br_en} : aluout;
            end
            ex_branch: begin
                branch_taken  = br_en;
                branch_target = input_pkg.pc + input_pkg.b_imm;
            end
            ex_jal: begin
                ex_result     = input_pkg.pc + 32'd4;
                branch_target = input_pkg.pc + input_pkg.j_imm;
                branch_taken  = 1'b1;
            end
            ex_jalr: begin
                ex_result     = input_pkg.pc + 32'd4;
                branch_target = (input_pkg.a + input_pkg.b) & 32'hfffffffe;
                branch_taken  = 1'b1;
            end
            ex_lui: begin
                ex_result = input_pkg.u_imm;
            end
            ex_auipc: begin
                ex_result = input_pkg.pc + input_pkg.u_imm;
            end
            default: begin
                ex_result     = '0;
                branch_target = '0;
                branch_taken  = 1'b0;
            end
        endcase
    end

    always_comb begin
        next_pc = branch_taken ? branch_target : (input_pkg.pc + 4);
    end
    
    always_ff @(posedge clk) begin
        if (rst || flush) begin
            execute_pkg <= '0;
        end
        else if (!stall) begin
            execute_pkg <= input_pkg;

            execute_pkg.aluout <= ex_result;
            execute_pkg.pc_wdata <= next_pc;
            execute_pkg.valid <= input_pkg.valid && instr_out_valid;
        end
    end
endmodule