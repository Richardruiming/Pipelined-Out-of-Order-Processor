module reservation_station
    import rv32i_types::*;
#(  parameter DEPTH = 5,
    parameter DEPTH_ADDR_BIT = 3) ( // we need 3 bits to address 5 entries
    input logic         clk,
    input logic         rst,
    input logic         stall,
    input logic         flush,
    input logic         broadcast_valid, // meaning that there is register that becomes newly available
    input logic [5:0]   broadcast_reg,   // the paddr of that register
    input RS_entry      instr_in,

    output logic        RS_empty, RS_full,
    output RS_entry     instr_out

);

    RS_entry RS [0:DEPTH];

    always_ff @( posedge clk ) begin 
        if (flush || rst) begin
            RS <= '0;
        end else if (broadcast_valid) begin
            for (logic [DEPTH_ADDR_BIT-1:0] i = 0; i < DEPTH; i++) begin
                if (RS[i].valid) begin
                    if (RS[i].use_rs1 && ~(RS[i].rs1_ready) && RS[i].rs1_paddr == broadcast_reg) begin
                        RS[i].rs1_ready <= 1'b1;
                    end
                    if (RS[i].use_rs2 && ~(RS[i].rs2_ready) && RS[i].rs2_paddr == broadcast_reg) begin
                        RS[i].rs2_ready <= 1'b1;
                    end
                end
            end
        end
    end



endmodule