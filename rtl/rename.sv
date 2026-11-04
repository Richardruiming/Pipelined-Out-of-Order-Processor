module rename 
    import rv32i_types::*;
(
    input logic         clk,
    input logic         rst,
    input logic         stall,
    input logic         flush,
    input  instr_pkg     decode_pkg

);

    // I think it's easier if RAT live inside the rename stage rather than the CPU,
    // we just need to broadcast and update the pointer when writeback happen
    RAT_entry          RAT [0:31]; // 31 architecture registers 


    always_ff @(posedge clk) begin
        if(rst) begin
            for (logic [6:0] i = 7'b0; i < 64; i++) begin
                RAT[i] <= '0;
            end
        end else if (decode_pkg.renamed) begin
            RAT[decode_pkg.rd_s].renamed <= 1'b1;
        end
    end
    
    
endmodule