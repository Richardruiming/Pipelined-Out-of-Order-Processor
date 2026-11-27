module queue_rewrite #(
    parameter DATA_WIDTH = 32, // Our "parameterizable" parameters
    parameter integer unsigned QUEUE_DEPTH = 16,
    parameter ADDR_WIDTH = 4 // make sure this is log(QUEUE_DEPTH)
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
   
    logic [DATA_WIDTH-1:0] mem [0:QUEUE_DEPTH-1];
    logic [ADDR_WIDTH-1:0] write_ptr, read_ptr;
    logic [ADDR_WIDTH:0] curr_count; // one extra bit so it can represent QUEUE_DEPTH (full)
    logic do_push, do_pop;

    assign empty = (curr_count == 0);
    assign full = (curr_count == (ADDR_WIDTH + 1)'(QUEUE_DEPTH));
    assign do_pop = pop && !empty;
    assign do_push = push && (!full || do_pop);
    assign dout = empty ? '0 : mem[read_ptr];

    always_ff @(posedge clk) begin
        if (rst || flush) begin
            write_ptr <= '0;
            read_ptr <= '0;
            curr_count <= '0;
            mem <= '{default: 'x};
        end else begin
            if (do_push) begin
                mem[write_ptr] <= din;
                write_ptr <= write_ptr + 1'b1; // this should wrap around by itself due to overflow
            end
            if (do_pop) begin
                read_ptr <= read_ptr + 1'b1;
            end
            case ({do_push, do_pop})
                2'b10: begin 
                    curr_count <= curr_count + 1'b1;
                end 
                2'b01: begin 
                    curr_count <= curr_count - 1'b1;
                end
                default: curr_count <= curr_count; // if both push and pop, or no-push-no-pop, count doesn't change
            endcase
        end
    end
endmodule