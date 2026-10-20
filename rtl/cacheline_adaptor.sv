module cacheline_adaptor (
    input   logic               clk,
    input   logic               rst,

    input   logic               dram_read,
    input   logic [63:0]        dram_rdata,
    // input   logic               data_consumed, // I don't think this feature is mandatory but I think this will be useful
   
    output  logic               adaptor_resp,
    output  logic [255:0]       adaptor_rdata
);  


    enum integer unsigned {
        IDLE,
        FIRST,
        SECOND,
        THIRD,
        FOURTH
    } state, state_next;

    always_comb begin 
        state_next   = state; 
        adaptor_resp = 1'b0; 

        unique case (state) 
            IDLE: begin 
                if (dram_read) begin 
                    state_next = FIRST; 
                end else begin 
                    state_next = IDLE; 
                end
            end 

            FIRST:  state_next = SECOND; 
            SECOND: state_next = THIRD; 
            THIRD:  state_next = FOURTH; 

            FOURTH: begin
                state_next = IDLE;
                adaptor_resp = 1'b1;
            end
            default: state_next = IDLE;
        endcase 

        if (dram_read && state != IDLE) begin
            state_next = FIRST;
            // $fatal(1, "ERROR: dram_read asserted while adaptor is still processing previous read.");
            $display("%c[1;31m[OVERLAPPING DRAM READ] current adaptor_rdata = %h, current state = %d%c[0m", 27, adaptor_rdata, state, 27);
        end
    end

    always_ff @( posedge clk ) begin
        if (rst) begin
            adaptor_rdata <= '0;
        end else begin
            case (state)
                IDLE:   adaptor_rdata <= adaptor_rdata; // not sure about this line, 
                                                        // if anything goes wrong is prob because adaptor latches the previous value
                FIRST:  adaptor_rdata[63:0]   <= dram_rdata;
                SECOND: adaptor_rdata[127:64]  <= dram_rdata;
                THIRD:  adaptor_rdata[191:128] <= dram_rdata;
                FOURTH: adaptor_rdata[255:192] <= dram_rdata;
            endcase
            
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