module cpu

(
    input   logic               clk,
    input   logic               rst,

    output  logic   [31:0]      dram_addr,
    output  logic               dram_read,
    output  logic               dram_write,
    output  logic   [63:0]      dram_wdata,
    input   logic               dram_ready,

    input   logic   [31:0]      dram_raddr,
    input   logic   [63:0]      dram_rdata,
    input   logic               dram_rvalid

);   
    logic [255:0]     unserialized_data; // output from the cacheline adaptor, input to the instruction cache
    logic [255:0]     instruction_cache_rdata; // output from the instruction cache, input to the cpu

    logic             instruction_cache_resp; 

    logic             fetch;

    logic [31:0]      inst_cache_addr;
    logic [3:0]       inst_cache_rmask; 
    logic             cacheline_adaptor_resp; 
    logic [31:0]      fetch_pc;
    logic [31:0]      fetched_inst; // this will be our actual fetch result 
    logic             lb_resp;
    logic             flush;
    logic             inst_queue_push;
    logic [31:0]      inst_queue_din;
    logic             inst_queue_full;
    logic             inst_queue_pop;
    logic [31:0]      inst_queue_dout;
    logic             inst_queue_empty;
    logic             imem_pending; // 1 if we have a pending fetch, 0 else 
    /////////////////////////
    assign dram_write = 1'b0;
    assign dram_wdata = 64'b0;
/////////////////////////////
    cacheline_adaptor adaptor(
        .clk(clk),
        .rst(rst),

        .dram_read(dram_read),
        .dram_rdata(dram_rdata),
        .dram_rvalid(dram_rvalid),
        .adaptor_resp(cacheline_adaptor_resp),
        .adaptor_rdata(unserialized_data)
    );


    instruction_cache icache(
        .clk(clk),
        .rst(rst),

        .ufp_addr(inst_cache_addr),
        .ufp_rmask(inst_cache_rmask),
        .ufp_wmask(4'b0000), 
        .ufp_rdata(instruction_cache_rdata),   // output port, to the cpu
        .ufp_wdata('0),
        .ufp_resp(instruction_cache_resp),     // output port

        .dfp_addr(dram_addr),                  // output port, to the dram
        .dfp_read(dram_read),                  // ok this is kinda tricky, data go from dram to the cacheline adaptor, then to the instruction cache
                                               // but the address goes straight from the instruction cache to the dram
           ////////////////////////////                                    
        // .dfp_write('0),                        // again I don't think the instruction cache will ever write to memory
        // .dfp_rdata(unserialized_data),         // cacheline adaptor output
        // .dfp_wdata('0),                        // I don't think the instruction cache will ever write to memory
        .dfp_write(),//cuz dfp_write ,dfp_wdata in instruction_cache is declear as" output",can't use 0
        .dfp_rdata(unserialized_data),
        .dfp_wdata(),
        ////////////////////////
        .dfp_resp(cacheline_adaptor_resp)
    );

    // linebuffer sits IN BETWEEN cpu and cache 
    linebuffer linebuffer(
        .clk(clk),
        .rst(rst),

        .flush(flush),
        .fetch(fetch),
        .pc_req(fetch_pc), // pc (instruction addr)
        .inst_out(fetched_inst), // fetched inst.
        .lb_resp(lb_resp),
        
        .inst_cache_rdata(instruction_cache_rdata),  // talk to cache 
        .inst_cache_resp(instruction_cache_resp),
        .inst_cache_addr(inst_cache_addr),
        .inst_cache_rmask(inst_cache_rmask)
    );

    // CP1 CHANGE BEGIN: connect the existing queue implementation.
    // Use 32-bit instructions; the queue_rewrite default width is specified
    // explicitly so this instance cannot accidentally become a 64-bit queue.
    queue_rewrite #(.DATA_WIDTH(32), .QUEUE_DEPTH(16), .ADDR_WIDTH(4)) inst_queue(
        .clk(clk),
        .rst(rst),
        .flush(flush),
        .push(inst_queue_push), // Existing lb_resp && fetch expression below.
        .din(fetched_inst),
        .full(inst_queue_full),
        .pop(inst_queue_pop),
        .dout(inst_queue_dout),
        .empty(inst_queue_empty)
    );

    // CP1 CHANGE: enable the fetch condition already present in this file.
    // A full queue pauses fetch; existing PC logic advances only on a push.
    assign fetch = !rst && !flush && !inst_queue_full;

    // CP1 ADD: no decoder yet. Default to no consumption; the new TB drives
    // this signal with force to model the future decoder's pop input only.
    assign inst_queue_pop = 1'b0;
    // CP1 CHANGE END
    //////////////////////
    // ONLY FOR TEST //
    //logic [31:0] fetch;
    ////////////////////////
    assign inst_queue_push = lb_resp && fetch; // only push if we have a new inst. and queue is not full

    // if reset, set pc to default
    // else, for now, if we push into queue, get next inst.
    always_ff @(posedge clk) begin
        if(rst) begin
            fetch_pc <= 32'hAAAAA000;
            imem_pending <= 1'b0;
            flush <= 1'b0;
        end
        else begin
            if(inst_queue_push) begin
                fetch_pc <= fetch_pc + 4;
            end
        end
    end
    


endmodule : cpu