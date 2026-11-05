module execute 
    import rv32i_types::*;
(
    input logic         clk, rst, flush, stall,
    input logic         instr_out_valid, // this comes from reservation station, meaning that the input instr is value
    input instr_pkg     input_pkg,
    output instr_pkg    execute_pkg,
    output logic        branch_taken,
    output logic [31:0] branch_target,
    output logic [63:0] branch_order,
    output logic [31:0] dmem_addr,
    output logic [3:0]  dmem_rmask,
    output logic [3:0]  dmem_wmask,
    output logic [31:0] dmem_wdata
);

    logic [31:0] aluout;
    logic [31:0] instr;
    logic [31:0] ex_result;
    logic [31:0] next_pc;
    logic        br_en;
    logic        ex_mem_op;
    logic [1:0]  mem_off;

    assign branch_order = input_pkg.order;
    
    logic signed   [31:0] as;
    logic signed   [31:0] bs;
    logic unsigned [31:0] au;
    logic unsigned [31:0] bu;

    assign as =   signed'(input_pkg.a);
    assign bs =   signed'(input_pkg.b);
    assign au = unsigned'(input_pkg.a);
    assign bu = unsigned'(input_pkg.b);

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
            ex_load: begin
                ex_result = input_pkg.a + input_pkg.b;
            end
            ex_store: begin
                ex_result = input_pkg.a + input_pkg.b;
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
    
    assign mem_off = ex_result[1:0];
    // requesting to memory one cycle before reaching to memory stage
    assign ex_mem_op  = input_pkg.valid && (input_pkg.is_load || input_pkg.is_store) && !stall;
    assign dmem_addr  = {ex_result[31:2], 2'b00};
    assign dmem_rmask = ex_mem_op ? (input_pkg.mem_rmask << mem_off) : '0;
    assign dmem_wmask = ex_mem_op ? (input_pkg.mem_wmask << mem_off) : '0;
    assign dmem_wdata = input_pkg.rs2_v << {mem_off, 3'b000};

    always_ff @(posedge clk) begin
        if (rst) begin
            execute_pkg <= '0;
        end
        else if (!stall) begin
            execute_pkg <= '0;
            execute_pkg.instr        <= input_pkg.instr;
            execute_pkg.pc          <= input_pkg.pc;
            execute_pkg.order       <= input_pkg.order;
            execute_pkg.rd_s        <= input_pkg.rd_s;
            execute_pkg.regf_we     <= input_pkg.regf_we;
            execute_pkg.aluout      <= ex_result;
            execute_pkg.br_en       <= branch_taken;
            execute_pkg.branch_target <= branch_target;
            execute_pkg.mem_rmask   <= input_pkg.mem_rmask << mem_off;
            execute_pkg.mem_wmask   <= input_pkg.mem_wmask << mem_off;
            execute_pkg.valid       <= input_pkg.valid;
            execute_pkg.pc_wdata    <= next_pc;
            execute_pkg.rs1_s       <= input_pkg.rs1_s;
            execute_pkg.rs2_s       <= input_pkg.rs2_s;
            execute_pkg.rs1_v       <= input_pkg.rs1_v;
            execute_pkg.rs2_v       <= input_pkg.rs2_v;
            execute_pkg.mem_wdata   <= input_pkg.rs2_v << {mem_off, 3'b000}; //we shift by byte which is 8 bits
            execute_pkg.funct3      <= input_pkg.funct3;
            execute_pkg.is_load     <= input_pkg.is_load;
            execute_pkg.is_store    <= input_pkg.is_store;
        end
    end
endmodule