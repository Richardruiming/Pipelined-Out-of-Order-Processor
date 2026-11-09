module cacheline_adaptor (
    input   logic               clk,
    input   logic               rst,

    input   logic               dram_read,
    input   logic [63:0]        dram_rdata,
    input   logic               dram_rvalid,
    // input   logic               data_consumed, // I don't think this feature is mandatory but I think this will be useful
   
    output  logic               adaptor_resp,
    output  logic [255:0]       adaptor_rdata
);  


    enum integer unsigned {
        IDLE,
        FIRST,
        SECOND,
        THIRD,
        FOURTH,
        DONE
    } state, state_next;

    always_comb begin 
        state_next   = state; 
        adaptor_resp = 1'b0; 

        unique case (state) 
            IDLE: begin 
                if (dram_read) begin 
                    // $display("[adaptor] dram read asserted");
                    state_next = FIRST; 
                end else begin 
                    state_next = IDLE; 
                end
            end 

            FIRST: begin
                  if (dram_rvalid) state_next = SECOND; 
                //   $display("[adaptor] FIRST STATE");
            end
            SECOND: begin
                // $display("[adaptor] SECOND STATE");
                 if (dram_rvalid) state_next = THIRD; 
            end
            THIRD: begin 
                if (dram_rvalid) state_next = FOURTH; 
                // $display("[adaptor] THIRD STATE");
            end
            FOURTH: begin 
                if (dram_rvalid) state_next = DONE;
                // $display("[adaptor] FOURTH STATE");
            end 
            DONE: begin
                state_next = IDLE;
                adaptor_resp = 1'b1;
                // $display("[adaptor] DONE State");
            end
            default: state_next = IDLE;
        endcase 

        if (dram_read && state != IDLE) begin
            state_next = FIRST;
        end
    end


    always_ff @( posedge clk ) begin
        if (rst) begin
            adaptor_rdata <= '0;
        end else begin
            case (state)
                IDLE:   adaptor_rdata <= adaptor_rdata; // not sure about this line, 
                                                        // if anything goes wrong is prob because adaptor latches the previous value
                FIRST: begin
                    if (dram_rvalid) begin
                        // $display("[adaptor] FIRST STATE, dram data = %h", dram_rdata);
                        adaptor_rdata[63:0]    <= dram_rdata;
                    end
                end
                SECOND: if (dram_rvalid) adaptor_rdata[127:64]  <= dram_rdata;
                THIRD:  if (dram_rvalid) adaptor_rdata[191:128] <= dram_rdata;
                FOURTH: if (dram_rvalid) adaptor_rdata[255:192] <= dram_rdata;
                DONE:   adaptor_rdata <= adaptor_rdata;
            endcase
            if (dram_read && state != IDLE) begin
                adaptor_rdata <= '0;
                // $display("%c[1;31m[OVERLAPPING DRAM READ] current state =%d%c[0m", 27, state, 27);
            end
            
        end
    end

    always_ff @( posedge clk ) begin
        if (rst) begin
            state <= IDLE;
        end else begin
            state <= state_next;
        end
    end

endmodule