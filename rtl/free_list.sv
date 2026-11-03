module free_list (
    input logic clk,
    input logic rst,
    input logic flush,

    input  logic       read_free,
    output logic [5:0] free_reg,

    input  logic       write_free,
    input  logic [5:0] write_reg,

    output logic full,
    output logic empty
);

    logic [5:0] mem [0:63];
    logic [5:0] write_ptr, read_ptr;
    logic [6:0] curr_count; // one extra bit so it can represent QUEUE_DEPTH (full)
    logic do_push, do_pop;

    assign empty = (curr_count == 0);
    assign full = (curr_count == 6'd64);
    assign do_pop = pop && !empty;
    assign do_push = push && (!full || do_pop);
    assign dout = empty ? '0 : mem[read_ptr];

    always_ff @(posedge clk) begin
        if (rst || flush) begin

            // read at head, start writing after 31 
            write_ptr <= 6'd32;
            read_ptr <= '0;
            curr_count <= 7'd32;
            
            // initialize the free list to registers 32-64
            // assuming 0-31 are allocated to arch registers 
            for(int i = 0; i < 32; i++){
                mem[i] <= 6'(i + 32);
            }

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