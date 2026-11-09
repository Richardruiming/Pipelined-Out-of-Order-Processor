module free_list (
    input logic clk,
    input logic rst,
    input logic flush,

    input  logic       read_free,
    output logic [5:0] free_reg,

    input  logic       write_free,
    input  logic [5:0] write_reg,

    output logic empty
);

    logic [5:0] mem [0:63];
    logic [5:0] write_ptr, read_ptr;
    logic [6:0] curr_count; // one extra bit so it can represent QUEUE_DEPTH (full)
    logic push, do_pop;
    // assign empty = '0;
    assign empty = (curr_count == 0);
    assign do_pop = read_free && !empty;
    assign free_reg = mem[read_ptr];
    assign push = write_free && ((curr_count < 64) || do_pop);

    always_ff @(posedge clk) begin
        if (rst || flush) begin

            // read at head, free_list starts full so we write to head 
            write_ptr <= 6'd32;
            read_ptr <= '0;
            curr_count <= 7'd32;
            
            // initialize the free list to registers 32-63 (p0-31 used for initial mappings)
            for (logic [6:0] i = 7'd0; i < 7'd64; i += 7'd1) begin
                mem[i[5:0]] <= 6'(i + 32);
            end

        end else begin
            read_ptr <= read_ptr;
            for (logic [6:0] i = 7'd0; i < 7'd64; i += 7'd1) begin
                mem[i[5:0]] <= mem[i[5:0]];
            end
            if (push) begin
                mem[write_ptr] <= write_reg;
                write_ptr <= write_ptr + 1'b1; // this should wrap around by itself due to overflow
            end
            if (do_pop) begin
                read_ptr <= read_ptr + 1'b1;
            end
            case ({push, do_pop})
                2'b10: begin 
                    curr_count <= curr_count + 1'b1;
                end 
                2'b01: begin 
                    curr_count <= curr_count - 1'b1;
                end
                default: begin 
                    curr_count <= curr_count; // if both push and pop, or no-push-no-pop, count doesn't change
                end
            endcase
        end
    end

endmodule