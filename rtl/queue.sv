module queue #(
    parameter DATA_WIDTH = 64,
    parameter QUEUE_DEPTH = 8
) (
    input  logic clk,
    input  logic rst,
    input  logic flush,
    input  logic push,
    input  logic [DATA_WIDTH-1:0] din,
    output logic full,
    input  logic pop,
    output logic [DATA_WIDTH-1:0] dout,
    output logic empty
);
   
    // Keep a pointer bit even for a single-entry FIFO. Width and depth must be positive.
    localparam ADDR_WIDTH = (QUEUE_DEPTH > 1) ? $clog2(QUEUE_DEPTH) : 1;
    localparam COUNT_WIDTH = $clog2(QUEUE_DEPTH + 1);
    localparam logic [COUNT_WIDTH-1:0] CAPACITY = COUNT_WIDTH'(QUEUE_DEPTH);
    localparam logic [ADDR_WIDTH-1:0] LAST_ADDR = ADDR_WIDTH'(QUEUE_DEPTH-1);
    logic [DATA_WIDTH-1:0] mem [0:QUEUE_DEPTH-1];
    logic [ADDR_WIDTH-1:0] wptr_q, rptr_q;
    logic [COUNT_WIDTH-1:0] count_q;
    logic do_push, do_pop;

    assign empty = (count_q == '0);
    assign full = (count_q == CAPACITY);

  
    // Even when full, accept a push only if a pop makes room.
    assign do_pop = pop && !empty;
    assign do_push = push && (!full || do_pop);

    // FWFT output: pop removes the visible head at the rising edge.
    assign dout = empty ? '0 : mem[rptr_q];

    always_ff @(posedge clk) begin
        if (rst || flush) begin
          
            // Reset the bookkeeping, not the whole memory.
            wptr_q <= '0;
            rptr_q <= '0;
            count_q <= '0;
        end else begin
            if (do_push) begin
                mem[wptr_q] <= din;
             
                // Wrap at the last entry, not at the pointer's numeric limit.
                wptr_q <= (wptr_q == LAST_ADDR)
                          ? '0 : wptr_q + 1'b1;
            end
            if (do_pop) begin
                rptr_q <= (rptr_q == LAST_ADDR)
                          ? '0 : rptr_q + 1'b1;
            end
            case ({do_push, do_pop})
                2'b10: count_q <= count_q + 1'b1;
                2'b01: count_q <= count_q - 1'b1;
                default: count_q <= count_q;
            endcase
        end
    end

    // No empty bypass: a simultaneous pop cannot consume the incoming item.
endmodule