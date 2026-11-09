module reservation_station
    import rv32i_types::*;
#(  parameter DEPTH = 5,
    parameter IN_ORDER = 0, // 1: only the oldest entry may issue (used for memory ops)
    parameter DEPTH_ADDR_BIT = 3) ( // we need 3 bits to address 5 entries
    input logic         clk, rst, stall, flush,
    input logic         broadcast_valid, // meaning that there is register that becomes newly available
    input logic [5:0]   broadcast_reg,   // the paddr of that register
    input logic         issue_hold,     
    input logic         instr_in_valid,  
    input instr_pkg      instr_in,

    output logic        RS_empty, RS_full, instr_out_valid,
    output instr_pkg    instr_out

);

    instr_pkg RS [DEPTH];

    logic [DEPTH-1:0]          ready;    
    logic                      issue_found, free_found;
    logic                      oldest_found;
    logic [3:0]                free_count;
    logic [DEPTH_ADDR_BIT-1:0] oldest_idx;
    logic [DEPTH_ADDR_BIT-1:0] issue_idx, free_idx;

    always_comb begin
        issue_found = 1'b0;
        free_found  = 1'b0;
        issue_idx   = '0;
        free_idx    = '0;
        RS_empty    = 1'b1;
        free_count  = '0;

        for (logic [DEPTH_ADDR_BIT:0] i = '0; i < (DEPTH_ADDR_BIT+1)'(DEPTH); i += (DEPTH_ADDR_BIT+1)'(1)) begin
            if (RS[i].valid) RS_empty = 1'b0;

            ready[i] = RS[i].valid && (~RS[i].uses_rs1 || RS[i].prs1_ready) && (~RS[i].uses_rs2 || RS[i].prs2_ready);

            if (ready[i] && !issue_found) begin // we found an instruction that we can output
                issue_found = 1'b1;
                issue_idx   = i[DEPTH_ADDR_BIT-1:0];
            end
            if (!RS[i].valid) free_count = free_count + 1'b1;
            if (!RS[i].valid && !free_found) begin
                free_found = 1'b1;
                free_idx   = i[DEPTH_ADDR_BIT-1:0];
            end
        end

        // report full one entry early: the instruction in rename may still be inserting
        // while decode decides whether it can proceed
        RS_full = (free_count <= 4'd1);

        if (IN_ORDER) begin // issue strictly oldest-first; order[7:0] wraps, so compare by signed difference
            oldest_found = 1'b0;
            oldest_idx   = '0;
            for (logic [DEPTH_ADDR_BIT:0] i = '0; i < (DEPTH_ADDR_BIT+1)'(DEPTH); i += (DEPTH_ADDR_BIT+1)'(1)) begin
                if (RS[i].valid) begin
                    if (!oldest_found || signed'(RS[i].order[7:0] - RS[oldest_idx].order[7:0]) < 0) begin
                        oldest_found = 1'b1;
                        oldest_idx   = i[DEPTH_ADDR_BIT-1:0];
                    end
                end
            end
            issue_found = oldest_found && ready[oldest_idx];
            issue_idx   = oldest_idx;
        end

    end

    always_ff @( posedge clk ) begin
        if (flush || rst) begin
            for (logic [DEPTH_ADDR_BIT:0] i = '0; i < (DEPTH_ADDR_BIT+1)'(DEPTH); i += (DEPTH_ADDR_BIT+1)'(1)) RS[i] <= '0;
            instr_out       <= '0;
            instr_out_valid <= 1'b0;
        end else begin
            instr_out       <= '0; // idle: don't leave a stale valid instruction on the output
            instr_out_valid <= 1'b0;

            if (broadcast_valid) begin
                for (logic [DEPTH_ADDR_BIT:0] i = '0; i < (DEPTH_ADDR_BIT+1)'(DEPTH); i += (DEPTH_ADDR_BIT+1)'(1)) begin
                    if (RS[i].valid) begin
                        if (RS[i].uses_rs1 && ~RS[i].prs1_ready && RS[i].prs_1 == broadcast_reg)
                            RS[i].prs1_ready <= 1'b1;
                        if (RS[i].uses_rs2 && ~RS[i].prs2_ready && RS[i].prs_2 == broadcast_reg)
                            RS[i].prs2_ready <= 1'b1;
                    end
                end
            end

            if (issue_found && !stall && !issue_hold) begin
                instr_out       <= RS[issue_idx];
                instr_out_valid <= 1'b1;
                RS[issue_idx].valid <= 1'b0;
            end

            if (instr_in_valid && free_found && !stall) begin
                RS[free_idx]       <= instr_in;
                RS[free_idx].valid <= 1'b1;
                if (broadcast_valid && instr_in.uses_rs1 && instr_in.prs_1 == broadcast_reg)
                    RS[free_idx].prs1_ready <= 1'b1;
                if (broadcast_valid && instr_in.uses_rs2 && instr_in.prs_2 == broadcast_reg)
                    RS[free_idx].prs2_ready <= 1'b1;
            end
        end
    end

endmodule
