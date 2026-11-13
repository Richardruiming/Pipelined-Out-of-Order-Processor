module execute 
    import rv32i_types::*;
(
    input logic         clk, rst, flush, stall,
    input logic         instr_out_valid, // this comes from reservation station, meaning that the input instr is value
    input instr_pkg     input_pkg,
    output instr_pkg    execute_pkg
);

    logic [31:0] aluout;
    logic [31:0] instr;
    logic [31:0] ex_result;
    logic [31:0] next_pc;
    logic [31:0] branch_target;
    logic [63:0] branch_order;
    logic        br_en, branch_taken;

    logic [31:0] alu_a, alu_b;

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
        // if (branch_taken) $display("BRANCH HAPPEN: at pc = %h. order = %h", input_pkg.pc, input_pkg.order);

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
                branch_target = (input_pkg.rs1_v + input_pkg.b) & 32'hfffffffe;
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
            execute_pkg.branch_taken <= branch_taken;
            execute_pkg.branch_target <= branch_target;
            execute_pkg.branch_order <= branch_order;
            execute_pkg.aluout <= ex_result;
            execute_pkg.pc_wdata <= next_pc;
            execute_pkg.valid <= input_pkg.valid && instr_out_valid;
        end
    end
endmodule