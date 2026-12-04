module btb #(
    parameter NUM_ENTRIES = 64,
    parameter NUM_ENTRIES_width = 6
) (
    input logic clk,
    input logic rst,

    // singals to cpu for predicting target 
    input logic [31:0]  pc,
    output logic        btb_hit,
    output logic [31:0] btb_target,

    // upadte btb after commit 
    input logic         update_en,
    input logic [31:0]  update_pc,
    input logic [31:0]  update_target
);

    // this is pretty much a small cache full of branch targets, which especially speeds up jump insts 

    localparam TAG_WIDTH = 32 - NUM_ENTRIES_width - 2; // how many bits to differentiate pc

    typedef struct packed {
        logic                 valid;
        logic [TAG_WIDTH-1:0] tag;
        logic [31:0]          target;
    } btb_entry;

    btb_entry entries [NUM_ENTRIES]; // actual tagret table 

    logic [NUM_ENTRIES_width-1:0] idx;
    logic [NUM_ENTRIES_width-1:0] update_idx;

    logic [TAG_WIDTH-1:0] tag;
    logic [TAG_WIDTH-1:0] update_tag;

    assign idx = pc[NUM_ENTRIES_width+1:2];
    assign update_idx = update_pc[NUM_ENTRIES_width+1:2];

    assign tag = pc[31:NUM_ENTRIES_width+2];
    assign update_tag = update_pc[31:NUM_ENTRIES_width+2];

    assign btb_hit = entries[idx].valid && (entries[idx].tag == tag); // we get a hit if input tag is equal to tag in corresponding idx in entries, similar to cache
    assign btb_target = btb_hit ? entries[idx].target : 32'd0; // if we get a hit, pass target 

    always_ff @(posedge clk) begin
        if(rst) begin
            for(integer unsigned i = 0; i < NUM_ENTRIES; i++) entries[i] <= '0; // clear entries on rst
        end
        else if(update_en) begin // update the table with new target info 
            entries[update_idx].valid <= 1'b1;
            entries[update_idx].tag <= update_tag;
            entries[update_idx].target <= update_target;
        end
    end

endmodule