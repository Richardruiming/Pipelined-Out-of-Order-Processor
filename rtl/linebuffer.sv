module linebuffer (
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
    input  logic        inst_cache_resp,
    output logic [31:0] inst_cache_addr,
    output logic [3:0]  inst_cache_rmask
);

    // REQUIRES pc_req TO BE CONSTANT UNTIL lb_resp //

    // this is essentially a mini cache between the cache
    // we look and see if the intruction request is a "hit"
    // if it is, return it, if not, make a request to the cache
    // this is READ ONLY, we never write instructions

    logic [31:0]  base_pc;
    logic [255:0] lb_data;  
    logic         hit;
    logic         valid_inst;
    logic         idle;

    always_ff @(posedge clk) begin
        if(rst || flush) begin
            base_pc <= '0;
            lb_data <= '0;
            valid_inst <= 1'b0;
            idle <= 1'b1;
        end
        else if(idle && fetch && !hit) begin
            // if we miss in linebuffer, change state to not idle 
            idle <= 1'b0;
        end
        else if(!idle && inst_cache_resp) begin
            // cache response, update linebuffer data 
            base_pc <= {pc_req[31:5], 5'b0};
            lb_data <= inst_cache_rdata;
            valid_inst <= 1'b1;
            idle <= 1'b1;
        end
    end

    always_comb begin

        // hit if we have a valid instruction and upper 27 bits of the request match
        // the upper 27 bits of the base addr of the cacheline 
        hit = valid_inst && (pc_req[31:5] == base_pc[31:5]);

        // if we are serving a request and hit, signal that data is ready to be read
        lb_resp = fetch && hit && idle;

        // we output the instruction specified by cacheline offset 
        inst_out = lb_data[32*pc_req[4:2] +: 32];

        // default values
        ////////////
        //inst_cache_addr = '0;
        ////////////
        inst_cache_addr = {pc_req[31:5], 5'b00000};
        inst_cache_rmask = 4'b0000;

        // miss in the linebuffer, need to fetch from cache (256 bit - 5 byte - aligned)
        // if(idle && fetch && !hit) begin
        //     inst_cache_addr = {pc_req[31:5], 5'b00000};
        //     inst_cache_rmask = 4'b1111;


        // 開始 miss 或正在等待 cache 時，持續維持請求
        if ((idle && fetch && !hit) || !idle) begin
            inst_cache_rmask = 4'b1111;
        end
        // end
    end

endmodule : linebuffer