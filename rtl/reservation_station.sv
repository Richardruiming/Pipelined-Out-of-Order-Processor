module reservation_station
    import rv32i_types::*;
#(  parameter DEPTH = 5,
    parameter DEPTH_ADDR_BIT = 3) ( // we need 3 bits to address 5 entries
    input logic         clk, rst, stall, flush,
    input logic         broadcast_valid, // meaning that there is register that becomes newly available
    input logic [5:0]   broadcast_reg,   // the paddr of that register
    input logic         instr_in_valid,  
    input RS_entry      instr_in,

    output logic        RS_empty, RS_full, instr_out_valid,
    output instr_pkg    instr_out

);

    RS_entry RS [DEPTH];

    logic [DEPTH-1:0]          ready;    
    logic                      issue_found, free_found;
    logic [DEPTH_ADDR_BIT-1:0] issue_idx, free_idx;

    always_comb begin
        issue_found = 1'b0;
        free_found  = 1'b0;
        issue_idx   = '0;
        free_idx    = '0;
        RS_empty    = 1'b1;

        for (logic [DEPTH_ADDR_BIT:0] i = 0; i < DEPTH; i++) begin
            if (RS[i].valid) RS_empty = 1'b0;

            ready[i] = RS[i].valid && (~RS[i].use_rs1 || RS[i].rs1_ready) && (~RS[i].use_rs2 || RS[i].rs2_ready);

            if (ready[i] && !issue_found) begin // we found an instruction that we can output
                issue_found = 1'b1;
                issue_idx   = i;
            end
            if (!RS[i].valid && !free_found) begin
                free_found = 1'b1;
                free_idx   = i;
            end
        end

        RS_full = ~free_found;

        if (broadcast_valid) begin
            if (instr_in.use_rs1 && instr_in.rs1_paddr == broadcast_reg) new_entry.rs1_ready = 1'b1;
            if (instr_in.use_rs2 && instr_in.rs2_paddr == broadcast_reg) new_entry.rs2_ready = 1'b1;
        end
    end

    always_ff @( posedge clk ) begin
        if (flush || rst) begin
            for (logic [DEPTH_ADDR_BIT:0] i = 0; i < DEPTH; i++) RS[i] <= '0;
            instr_out       <= '0;
            instr_out_valid <= 1'b0;
        end else begin
            instr_out_valid <= 1'b0;

            if (broadcast_valid) begin
                for (logic [DEPTH_ADDR_BIT:0] i = 0; i < DEPTH; i++) begin
                    if (RS[i].valid) begin
                        if (RS[i].use_rs1 && ~RS[i].rs1_ready && RS[i].rs1_paddr == broadcast_reg)
                            RS[i].rs1_ready <= 1'b1;
                        if (RS[i].use_rs2 && ~RS[i].rs2_ready && RS[i].rs2_paddr == broadcast_reg)
                            RS[i].rs2_ready <= 1'b1;
                    end
                end
            end

            if (issue_found && !stall) begin
                instr_out       <= RS[issue_idx].instr;
                instr_out_valid <= 1'b1;
                RS[issue_idx].valid <= 1'b0;
            end

            if (instr_in_valid && free_found && !stall) begin
                RS[free_idx] <= instr_in;
            end
        end
    end

endmodule
