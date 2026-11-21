module rename 
    import rv32i_types::*;
(
    input logic         clk,
    input logic         rst,
    input logic         flush,
    input logic         rob_push,
    input logic [3:0]   rob_tail_idx, // to populate rob_idx in decode pkg
    input logic [5:0]   free_reg,
    input  instr_pkg    decode_pkg,
    output instr_pkg    rename_pkg,
    output instr_pkg    rename_comb_pkg, // output for ROB, without it we have timing mismatch for rob_push
    input logic       rrat_we, // commit stage ports, need to wb to rrat 
    input logic [4:0] rrat_rd_addr,
    input logic [5:0] rrat_rd_paddr,
    output logic [5:0] old_preg,
    output logic [5:0] committed_map [0:31] // this tells free list which registers are free upon flush 
);

    // I think it's easier if RAT live inside the rename stage rather than the CPU,
    // we just need to broadcast and update the pointer when writeback happen
    RAT_entry          RAT [0:31]; // speculative arch reg mapping 
    RAT_entry          RRAT [0:31]; // comitted arch reg mapping
    instr_pkg          rename_pkg_next; 

    assign old_preg = RRAT[rrat_rd_addr].paddr; // old reg to free

    always_comb begin
        for(logic [5:0] i = 6'd0; i < 6'd32; i = i + 6'd1) begin
            committed_map[i[4:0]] = RRAT[i[4:0]].paddr;
        end
    end     

    always_comb begin 
        rename_pkg_next = decode_pkg;
        rename_pkg_next.rob_idx = rob_tail_idx;

        // we also need to set the source register paddrs 
        rename_pkg_next.prs_1 = '0;
        if(decode_pkg.uses_rs1 && decode_pkg.rs1_s != 5'd0) begin
            rename_pkg_next.prs_1 = RAT[decode_pkg.rs1_s].paddr;
        end

        rename_pkg_next.prs_2 = '0;
        if(decode_pkg.uses_rs2 && decode_pkg.rs2_s != 5'd0) begin
            rename_pkg_next.prs_2 = RAT[decode_pkg.rs2_s].paddr;
        end

        // set the new renamed destination register
        rename_pkg_next.prd = '0;
        if(decode_pkg.regf_we && decode_pkg.rd_s != 5'd0) begin
            rename_pkg_next.prd = free_reg;
        end

        rename_comb_pkg = rename_pkg_next;
    end

    always_ff @(posedge clk) begin
        if(rst) begin
            rename_pkg <= '0; // clear pkg on reset
            for (logic [5:0] i = 6'b0; i < 6'd32; i += 6'd1) begin
                RAT[i].paddr <= 6'(i); // map RAT and RRAT values to first 32 regs of preg initially 
                RRAT[i].paddr <= 6'(i);
            end 
        end else if (flush) begin
            rename_pkg <= '0; 
            RAT <= RRAT;
            if (rrat_we) begin
                // this can kill us because there is a chance when RRAT is being written the same cycle 
                // that we flush, which is common when there is a jump. We flush the pipeline while 
                // committing a ROB entry
                RAT[rrat_rd_addr].paddr  <= rrat_rd_paddr;
                RRAT[rrat_rd_addr].paddr <= rrat_rd_paddr;
            end
        end else begin 
            rename_pkg <= '0; // default 
            if (rob_push) begin // synced up so that on rob push, we get new pkg
                rename_pkg <= rename_pkg_next;

                if(decode_pkg.regf_we && decode_pkg.rd_s != 5'd0) begin // only rename if we write back to des. reg or dest. reg is not a0
                    // $display("pc = %h, order = %d :RENAMING AR %d to PR p%d", decode_pkg.pc, decode_pkg.order, decode_pkg.rd_s, free_reg);
                    RAT[decode_pkg.rd_s].paddr <= free_reg;
                end
            end
            if(rrat_we) begin // write new committed value to rrat 
                RRAT[rrat_rd_addr].paddr <= rrat_rd_paddr;
            end
        end
    end
    
    
endmodule