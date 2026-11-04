module rename 
    import rv32i_types::*;
(
    input logic         clk,
    input logic         rst,
    input logic         stall,
    input logic         flush,
    input logic         rob_push,
    input logic [3:0]   rob_tail_idx, // to populate rob_idx in decode pkg
    input logic [5:0]   free_reg,
    input  instr_pkg    decode_pkg,
    output instr_pkg    rename_pkg,
    output instr_pkg    rename_comb_pkg // output for ROB 

);

    // I think it's easier if RAT live inside the rename stage rather than the CPU,
    // we just need to broadcast and update the pointer when writeback happen
    RAT_entry          RAT [0:31]; // 31 architecture registers
    instr_pkg          rename_pkg_next; 

    always_comb begin 
        rename_pkg_next = decode_pkg;
        rename_pkg_next.rob_idx = rob_tail_idx;
        
        // indicate if source operands are from rrf (arf) or pfr
        rename_pkg_next.rs1_uses_prf = decode_pkg.uses_rs1 && RAT[decode_pkg.rs1_s].renamed
                                        && (decode_pkg.rs1_s != 5'd0);
        rename_pkg_next.rs2_uses_prf = decode_pkg.uses_rs2 && RAT[decode_pkg.rs2_s].renamed
                                        && (decode_pkg.rs2_s != 5'd0);

        // we also need to set the source register paddrs if they have been renamed
        rename_pkg_next.prs_1 = '0;
        if(decode_pkg.uses_rs1 && decode_pkg.rs1_s != 5'd0) begin
            if(RAT[decode_pkg.rs1_s].renamed) begin
                rename_pkg_next.prs_1 = RAT[decode_pkg.rs1_s].paddr;
            end
        end

        rename_pkg_next.prs_2 = '0;
        if(decode_pkg.uses_rs2 && decode_pkg.rs2_s != 5'd0) begin
            if(RAT[decode_pkg.rs2_s].renamed) begin
                rename_pkg_next.prs_2 = RAT[decode_pkg.rs2_s].paddr;
            end
        end

        // set the new renamed destination register
        rename_pkg_next.prd = '0;
        if(decode_pkg.regf_we && decode_pkg.rd_s != 5'd0) begin
            rename_pkg_next.prd = free_reg;
        end

        rename_comb_pkg = rename_pkg_next; // after all the assigning, output pkg for rob
    end

    always_ff @(posedge clk) begin
        if(rst || flush) begin
            rename_pkg <= '0; // clear pkg on reset
            for (logic [5:0] i = 6'b0; i < 32; i++) begin
                RAT[i] <= '0;
            end
        end else begin 
            rename_pkg <= '0; // default 
            if (rob_push) begin // synced up so that on rob push, we get new pkg
                rename_pkg <= rename_pkg_next;

                if(decode_pkg.regf_we && decode_pkg.rd_s != 5'd0) begin // only rename if we write back to des. reg or dest. reg is not a0
                    $display("pc = %h, order = %d :RENAMING AR %d to PR p%d", decode_pkg.pc, decode_pkg.order, decode_pkg.rd_s, free_reg);
                    RAT[decode_pkg.rd_s].renamed <= 1'b1; 
                    RAT[decode_pkg.rd_s].paddr <= free_reg;
                end
            end
        end
    end
    
    
endmodule