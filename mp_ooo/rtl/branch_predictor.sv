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
    input  logic [NUM_ENTRIES_width-1:0] update_idx // we now pass in the index instead of pc becuase ghr changes during execution, so its not direct pc -> index map anymore 
);
    
    logic [1:0] counter [NUM_ENTRIES];
    logic [NUM_ENTRIES_width-1:0] idx;
    logic [NUM_ENTRIES_width-1:0] ghr; // global history register, remembers the recent branch history 

    assign idx = pc[NUM_ENTRIES_width+1:2] ^ ghr; // gshare xors pc with global history 
    assign prediction_idx = idx;
    
    assign branch_prediction = counter[idx][1];

    always_ff @(posedge clk) begin
        if (rst) begin
            ghr <= '0; // 0 out global history on reset 
            for (integer unsigned i = 0; i < NUM_ENTRIES; i++) counter[i] <= 2'b01; // weakly not-taken at reset。
        end else if (update_en) begin
            if (update_taken  && counter[update_idx] != 2'b11) counter[update_idx] <= counter[update_idx] + 2'd1;
            if (!update_taken && counter[update_idx] != 2'b00) counter[update_idx] <= counter[update_idx] - 2'd1;
            ghr <= {ghr[NUM_ENTRIES_width-2:0], update_taken};
        end
    end
endmodule
