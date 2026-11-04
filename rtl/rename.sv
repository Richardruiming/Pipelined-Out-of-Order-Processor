module rename 
    import rv32i_types::*;
(
    input logic         clk,
    input logic         rst,
    input logic         stall,
    input logic         flush,
    input logic [5:0]   free_reg,
    input  instr_pkg    decode_pkg,
    output instr_pkg    rename_pkg

);

    // I think it's easier if RAT live inside the rename stage rather than the CPU,
    // we just need to broadcast and update the pointer when writeback happen
    RAT_entry          RAT [0:31]; // 31 architecture registers
    instr_pkg          rename_pkg_next; 

    always_comb begin 
        rename_pkg_next = decode_pkg;
        rename_pkg_next.prd = free_reg;
    end

    always_ff @(posedge clk) begin
        if(rst) begin
            for (logic [6:0] i = 7'b0; i < 64; i++) begin
                RAT[i] <= '0;
            end
        end else if (decode_pkg.renamed) begin
            $display("pc = %h, order = %d :RENAMING AR %d to PR p%d", decode_pkg.pc, decode_pkg.order, decode_pkg.rd_s, free_reg);
            RAT[decode_pkg.rd_s].renamed <= 1'b1; 
            RAT[decode_pkg.rd_s].paddr <= free_reg;
            rename_pkg <= rename_pkg_next;
        end
    end
    
    
endmodule