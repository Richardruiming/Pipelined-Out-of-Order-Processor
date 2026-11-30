module branch_predictor #(
    parameter NUM_ENTRIES = 64,
    parameter NUM_ENTRIES_width = 6
) (
    input  logic        clk,
    input  logic        rst,
    // input  logic [31:0] pc,
    output logic        branch_prediction,

    // these are the signals to update the predictor after the branch is resolved
    input  logic        update_en,
    input  logic [31:0] update_pc,
    input  logic        update_taken
);
    logic [1:0] counter [NUM_ENTRIES];
    logic [31:0] pc;
    // assign pc = '0;
    logic [NUM_ENTRIES_width-1:0] idx;
    logic [NUM_ENTRIES_width-1:0] update_idx;

    assign idx = pc[NUM_ENTRIES_width+1:2];
    assign update_idx = update_pc[NUM_ENTRIES_width+1:2];

    assign branch_prediction = counter[idx][1];

    always_ff @(posedge clk) begin
        if (rst) begin
            for (integer unsigned i = 0; i < NUM_ENTRIES; i++) counter[i] <= 2'b01; // weakly not-taken at reset。
        end else if (update_en) begin
            if (update_taken  && counter[update_idx] != 2'b11) counter[update_idx] <= counter[update_idx] + 2'd1;
            if (!update_taken && counter[update_idx] != 2'b00) counter[update_idx] <= counter[update_idx] - 2'd1;
        end
    end
endmodule
