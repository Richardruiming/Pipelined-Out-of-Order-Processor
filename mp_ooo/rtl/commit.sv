module commit 
import rv32i_types::*;
(
    input logic        rst,

    input logic        rob_empty,
    input logic        store_done, // we make sure we don't pop a new instruction 
                                   // when we haven't finished the last store
    input logic        bp_update_ready, // so we know when sram can update prediction
    input rob_entry    rob_dout,
    output logic       rob_pop,

    output logic       rrat_we,
    output logic [4:0] rrat_rd_addr,
    output logic [5:0] rrat_rd_paddr,

    input logic  [5:0] old_preg,

    output logic       write_free,
    output logic [5:0] write_reg,
    output logic        branch_flush,
    output logic [31:0] branch_target
);

always_comb begin
    rob_pop = 1'b0; // defaults
    rrat_we = 1'b0;
    rrat_rd_addr = '0;
    rrat_rd_paddr = '0;
    write_free = 1'b0;
    write_reg = '0;
    branch_flush = 1'b0;
    branch_target = '0;

    if(!rst && !rob_empty && rob_dout.valid && rob_dout.complete && (!(|rob_dout.mem_wmask) || store_done) && ((rob_dout.op_type != ex_branch) || bp_update_ready)) begin // pop if rob head is valid and complete
        rob_pop = 1'b1;

        if(rob_dout.regf_we && rob_dout.rd_addr != 5'd0) begin // wb to rrat if we write to rd
            rrat_we = 1'b1;
            rrat_rd_addr = rob_dout.rd_addr; // write our new committed reg to the rrat 
            rrat_rd_paddr = rob_dout.rd_paddr;

            write_free = 1'b1; // write to free list the old value in rrat (aka the old committed reg overwritten by our new commit)
            write_reg = old_preg;
        end

        // flush if the predicted branch is not equal to the actual pc value we used 
        // in execute, we assign pc_wdata to next_pc, so we can use it here to compare branch target to acual next pc 
        if((rob_dout.op_type == ex_branch || rob_dout.op_type == ex_jal || rob_dout.op_type == ex_jalr)
            && (rob_dout.predicted_branch_target != rob_dout.pc_wdata)) begin
            branch_flush = 1'b1;
            branch_target = rob_dout.pc_wdata;
        end
    end
end

endmodule 