module linebuffer #(
    parameter integer unsigned PREFETCH_DISTANCE = 3 // determines how many lines we fetch after the initial 
) (
    input  logic        clk,
    input  logic        rst,

    // request & actual output
    input  logic        flush,
    input  logic        fetch,
    input  logic [31:0] pc_req,
    output logic [31:0] inst_out,
    output logic        lb_resp,

    // signals to cache
    input  logic [255:0] inst_cache_rdata,
    input  logic         inst_cache_resp,
    output logic [31:0]  inst_cache_addr,
    output logic [3:0]   inst_cache_rmask
);

    // this is essentially a mini cache between the cache
    // we look and see if the intruction request is a "hit"
    // if it is, return it, if not, make a request to the cache
    // this is READ ONLY, we never write instructions

    // to prefetch, we store 4 cachelines instead of 1
    logic [26:0]  base_line [0:3];
    logic [255:0] lb_data [0:3];  
    logic         valid_inst [0:3];
    logic [1:0]   age [0:3];

    logic [26:0] req_line; // pc we are requesting 
    logic hit;
    logic [1:0] hit_idx; // which line contains a hit 

    logic idle;
    logic [31:0] pending_addr;
    logic pending_prefetch; // 0 - we are requesting an actually requested line, 1 - we are prefetching a line 

    logic [2:0] ahead_hit; 
    logic prefetch_found;
    logic [26:0] prefetch_line;
    logic launch_demand, launch_prefetch;

    // replacement variables 
    logic fill_victim_found;
    logic [1:0] fill_victim;
    logic fill_accept;
    logic touch_valid;
    logic [1:0] touch_idx;

    assign req_line = pc_req[31:5]; // line to request to cache

    // always look for a line hit
    always_comb begin
        hit = 1'b0;
        hit_idx = '0;
        for(integer i = 0; i < 4; i++) begin
            if(valid_inst[i] && base_line[i] == req_line) begin
                hit = 1'b1;
                hit_idx = 2'(i);
            end
        end
    end

    assign lb_resp = !rst && fetch && hit && !flush; // inst is available 
    assign inst_out = hit ? lb_data[hit_idx][32*pc_req[4:2] +: 32] : '0; // selects the inst from the 4 cachelines and the place within one of the cachelines

    // this does two things,
    // first, it looks to see if we have any future cachelines already
    // for example, say we are requesting x1000 and we have x1040 and x1060, we want to prefetch x1020 as well,
    // this is represented with ahead_hit[], which tells us which of the future cachelines we have,
    // in the above example, ahead hit would be 110 becuase we have the lines that are 3 and 2 lines away, but not 1 away 
    // then, we look for the closest address to prefetch, if we need to prefetch any,
    // in the above example, that would be x1020
    // if, for example, we didn't have x1020 and x1040, ahead_hit would be 100 and the second for loop would choose x1020 since it's closer to the true request
    // idk this is kinda complicated lol 
    always_comb begin
        ahead_hit = '0;
        for(integer d = 1; d <= 3; d++) begin
            for(integer i = 0; i < 4; i++) begin
                if(valid_inst[i] && base_line[i] == req_line + 27'(d))
                    ahead_hit[d-1] = 1'b1;
            end
        end
        prefetch_found = 1'b0;
        prefetch_line = '0;
        for(integer d = 1; d <= 3; d++) begin
            if(d <= (PREFETCH_DISTANCE) && !ahead_hit[d-1] && !prefetch_found) begin
                prefetch_found = 1'b1;
                prefetch_line = req_line + 27'(d);
            end
        end
    end

    assign launch_demand = !rst && idle && fetch && !flush && !hit; // retrieve a cacheline we don't have
    assign launch_prefetch = !rst && idle && fetch && !flush && hit && prefetch_found; // retrieve a future cacheline while we wait 

    assign inst_cache_addr = idle ? {req_line, 5'b0} : pending_addr;
    assign inst_cache_rmask = (!rst && !idle) ? 4'b1111 : 4'b0000;

    // choose which cacheline to exvict when we get a new one 
    always_comb begin
        fill_victim_found = 1'b0;
        fill_victim = '0;
        for(integer i = 0; i < 4; i++) begin 
            if(!fill_victim_found && !valid_inst[i]) begin // if we have an empty slot, fill it 
                fill_victim_found = 1'b1;
                fill_victim = 2'(i);
            end
        end
        if(!fill_victim_found) begin // if not empty slots, we use LRU logic to replace the oldest used cacheline 
            for(integer i = 0; i < 4; i++) begin
                if((!hit || 2'(i) != hit_idx) && (!pending_prefetch || (base_line[i] - req_line > 27'(PREFETCH_DISTANCE)))) begin // don't replace line currently being read, or line that is within our current prefetch distance 
                    if(!fill_victim_found || age[i] > age[fill_victim]) begin // find oldest cacheline 
                        fill_victim_found = 1'b1;
                        fill_victim = 2'(i);
                    end
                end
            end
        end
    end

    assign fill_accept = !rst && !idle && inst_cache_resp && fill_victim_found && (!pending_prefetch || (pending_addr[31:5] - req_line <= 27'(PREFETCH_DISTANCE))); // only replace cacheline if new one is serving a direct request or the prefetched prequest is within the window 
    assign touch_valid = fill_accept || lb_resp; // only update age metadata if we evict old cacheline or use one 
    assign touch_idx = fill_accept ? fill_victim : hit_idx; // most recently used is either the filled victim idx or the recently read idx 

    always_ff @(posedge clk) begin
        if(rst) begin
            idle <= 1'b1;
            pending_addr <= '0;
            pending_prefetch <= 1'b0;
            for(integer i = 0; i < 4; i++) begin
                base_line[i] <= '0;
                lb_data[i] <= '0;
                valid_inst[i] <= 1'b0;
                age[i] <= 2'(i); // init ages 
            end
        end else begin
            if (launch_demand) begin // serving actual needed icache req
                pending_addr <= {req_line, 5'b0};
                pending_prefetch <= 1'b0;
                idle <= 1'b0;
            end else if (launch_prefetch) begin // looking forward to future addrs 
                pending_addr <= {prefetch_line, 5'b0};
                pending_prefetch <= 1'b1;
                idle <= 1'b0;
            end else if (!idle && inst_cache_resp) begin // if we get cache resp, this is where we fill the victim buffer with new data 
                idle <= 1'b1;
                if (fill_accept) begin
                    base_line[fill_victim] <= pending_addr[31:5];
                    lb_data[fill_victim] <= inst_cache_rdata;
                    valid_inst[fill_victim] <= 1'b1;
                end
            end

            if (touch_valid) begin // update ages for LRU 
                for (integer i = 0; i < 4; i++) begin
                    if (2'(i) == touch_idx)
                        age[i] <= 2'd0;
                    else if (age[i] < age[touch_idx])
                        age[i] <= age[i] + 2'd1;
                end
            end
        end
    end

endmodule : linebuffer
