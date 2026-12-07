module branch_predictor #(
    parameter NUM_ENTRIES = 64,
    parameter NUM_ENTRIES_width = 6
) (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] pc,
    output logic        branch_prediction,
    output logic [NUM_ENTRIES_width-1:0] prediction_idx, 


    // these are the signals to update the predictor after the branch is resolved
    input  logic        update_en,
    input  logic        update_taken,
    input  logic [NUM_ENTRIES_width-1:0] update_idx, // we now pass in the index instead of pc becuase ghr changes during execution, so its not direct pc -> index map anymore 

    output logic prediction_valid,
    output logic update_ready, // indicates we can accept new branch update 
    output logic init_done // indicate sram has reset 
);
    
    // the counter is no longer ff, it is sram 
    logic [NUM_ENTRIES_width-1:0] idx;
    logic [NUM_ENTRIES_width-1:0] ghr; // global history register, remembers the recent branch history   
    
    assign idx = pc[NUM_ENTRIES_width+1:2] ^ ghr; // gshare xors pc with global history 
   
    // signals for the counter updating port 
    logic csb0;
    logic web0;
    logic [NUM_ENTRIES_width-1:0] addr0;
    logic [1:0] din0;
    logic [1:0] dout0;

    // signals for prediction read only port 
    logic csb1;
    logic [NUM_ENTRIES_width-1:0] addr1;
    logic [1:0] dout1;

    enum logic [1:0] {
        INIT, // clear array after reset 
        IDLE, // ready to read prediction
        UPDATE_WRITE // update the predictor from branch commit 
    } state;

    logic [NUM_ENTRIES_width-1:0] init_idx;
    
    // save the branch update info 
    logic [NUM_ENTRIES_width-1:0] saved_update_idx;
    logic saved_update_taken;

    // save the prediction info 
    logic [31:0] saved_pc;
    logic [NUM_ENTRIES_width-1:0] saved_prediction_idx;
    logic read_valid;

    assign init_done = (state != INIT) && !rst;
    assign update_ready = (state == IDLE) && !rst;

    assign addr1 = idx; // read address is prediction index

    assign csb1 = !init_done || (!csb0 && !web0 && addr0 == addr1); // read bp if we are done initializing and we aren't updating predictor
    assign prediction_valid = init_done && read_valid && (saved_pc == pc);
    assign prediction_idx = saved_prediction_idx;
    assign branch_prediction = prediction_valid ? dout1[1] : 1'b0; // the actual prediction is from reading read only port 

    branch_predictor_array predictor_sram (
        // r/w port
        .clk0(clk),
        .csb0(csb0),
        .web0(web0),
        .addr0(addr0),
        .din0(din0),
        .dout0(dout0),

        // read only port
        .clk1(clk),
        .csb1(csb1),
        .addr1(addr1),
        .dout1(dout1)
    );

    // save prediction info, sram takes multiple cycles
    always_ff @(posedge clk) begin
        if(rst) begin
            saved_pc <= '0;
            saved_prediction_idx <= '0;
            read_valid <= 1'b0;
        end else begin
            read_valid <= !csb1;
            if(!csb1) begin
                saved_pc <= pc;
                saved_prediction_idx <= idx;
            end
        end
    end

    // sram port control
    always_comb begin
        csb0 = 1'b1;
        web0 = 1'b1;
        addr0 = '0;
        din0 = '0;

        if(!rst) begin
            case(state)
                INIT: begin // zero out sram, write weak NT to every addr
                    csb0 = 1'b0; 
                    web0 = 1'b0;
                    addr0 = init_idx;
                    din0 = 2'b01;
                end

                IDLE: begin
                    if(update_en) begin // if we get an update, start reading from idx 
                        csb0 = 1'b0;
                        web0 = 1'b1;
                        addr0 = update_idx;
                    end
                end

                UPDATE_WRITE: begin
                    csb0 = 1'b0;
                    web0 = 1'b0;
                    addr0 = saved_update_idx;

                    din0 = dout0; // default 
                    
                    // update prediction
                    if(saved_update_taken && dout0 != 2'b11) 
                        din0 = dout0 + 2'd1;
                    else if(!saved_update_taken && dout0 != 2'b00)
                        din0 = dout0 - 2'd1;
                end

                default: begin
                end
            endcase
        end
    end

    always_ff @(posedge clk) begin
        if(rst) begin
            state <= INIT;
            init_idx <= '0;
            ghr <= '0;
            saved_update_idx <= '0;
            saved_update_taken <= 1'b0;
        end else begin
            case(state) 
                INIT: begin
                    if(init_idx == NUM_ENTRIES_width'(NUM_ENTRIES - 1)) // done initing 
                        state <= IDLE;
                    else
                        init_idx <= init_idx + 1'b1; // go to next addr to init
                end

                IDLE: begin
                    if(update_en) begin // if new branch update, update ghr and go to update_write
                        saved_update_idx <= update_idx;
                        saved_update_taken <= update_taken;

                        ghr <= {ghr[NUM_ENTRIES_width-2:0], update_taken};
                        state <= UPDATE_WRITE;
                    end
                end
                
                UPDATE_WRITE: begin
                    state <= IDLE;
                end

                default: begin
                    state <= INIT;
                    init_idx <= '0;
                end
            endcase
        end
    end
endmodule
