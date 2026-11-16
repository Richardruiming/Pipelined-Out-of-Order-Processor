module free_list (
    input logic clk,
    input logic rst,
    input logic flush,

    input  logic       read_free,
    output logic [5:0] free_reg,

    input  logic       write_free,
    input  logic [5:0] write_reg,

    input logic [5:0] committed_map [0:31],

    input logic       rrat_we,
    input logic [4:0] rrat_rd_addr,
    input logic [5:0] rrat_rd_paddr,

    output logic empty
);

    logic [5:0] mem [0:63];
    logic [5:0] write_ptr, read_ptr;
    logic [6:0] curr_count; // one extra bit so it can represent QUEUE_DEPTH (full)
    logic push, do_pop;
    logic [63:0] used_regs;
    logic [5:0] rebuilt_mem [0:63]; // for flush
    logic [6:0] rebuilt_count;
    logic [6:0] count;
    // assign empty = '0;
    assign empty = (curr_count == 0);
    assign do_pop = read_free && !empty && !flush;
    assign free_reg = mem[read_ptr];
    assign push = write_free && ((curr_count < 64) || do_pop) && !flush;

    // here, we mark all the registers currently being used, for flush 
    always_comb begin
        used_regs = '0;
        rebuilt_count = '0;

        for(logic [5:0] i = 6'd0; i < 6'd32; i = i + 6'd1) begin
            if(rrat_we && rrat_rd_addr == i[4:0]) begin // writeback allocates a reg for jalr and jal on same cycle, so add it if necessary
                used_regs[rrat_rd_paddr] = 1'b1;
            end
            else begin      
                used_regs[committed_map[i[4:0]]] = 1'b1; // rename gives us all current renamed regs 
            end
        end

        for (logic [6:0] i = 7'd0; i < 7'd64; i = i + 7'd1) begin // default cleared memory
            rebuilt_mem[i[5:0]] = '0;
        end

        for (logic [6:0] i = 7'd0; i < 7'd64; i = i + 7'd1) begin
            if (!used_regs[i[5:0]]) begin // if we have unused registers, we will use them to reconstruct free list after flush
                rebuilt_mem[rebuilt_count[5:0]] = i[5:0];
                rebuilt_count = rebuilt_count + 7'd1;
            end
        end
    end


    always_ff @(posedge clk) begin
        if (rst) begin

            // read at head, free_list starts full so we write to head 
            write_ptr <= 6'd32;
            read_ptr <= '0;
            curr_count <= 7'd32;
            
            // initialize the free list to registers 32-63 (p0-31 used for initial mappings)
            for (logic [6:0] i = 7'd0; i < 7'd64; i += 7'd1) begin
                mem[i[5:0]] <= 6'(i + 32);
            end
        end
        else if (flush) begin
            read_ptr <= '0; // read ptr back to head
            write_ptr <= rebuilt_count[5:0]; 
            curr_count <= rebuilt_count;

            for (logic [6:0] i = 7'd0; i < 7'd64; i = i + 7'd1) begin // rebuilt free list with unused regs 
                mem[i[5:0]] <= rebuilt_mem[i[5:0]]; 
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