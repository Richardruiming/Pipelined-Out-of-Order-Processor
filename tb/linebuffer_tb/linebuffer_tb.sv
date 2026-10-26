logic        fetch;
logic [31:0] pc_req;
logic [31:0] inst_out;
logic        lb_resp;

logic [255:0] inst_cache_rdata;
logic         inst_cache_resp;
logic [31:0]  inst_cache_addr;
logic [3:0]   inst_cache_rmask;

linebuffer dut (
    .rst(rst),
    .clk(clk),
    .fetch(fetch),
    .pc_req(pc_req),
    .inst_cache_rdata(inst_cache_rdata),
    .inst_cache_resp(inst_cache_resp),
    
    .inst_out(inst_out),
    .lb_resp(lb_resp),
    .inst_cache_addr(inst_cache_addr),
    .inst_cache_rmask(inst_cache_rmask)
);

task read_hit(
    input logic [31:0] addr,
    input logic [31:0] expected_inst
);

    // send out request 
    @(negedge clk);
    fetch = 1'b1;
    pc_req = addr;

    // wait 
    #1;

    // a hit should result in an immediate response
    assert(lb_resp === 1'b1)
        else $display("lb did not respond to a hit");

    // check for correct inst 
    assert(inst_out === expected_inst)
        else $display("wrong instruction: expected %h, got %h", expected_inst, inst_out);

    // make sure we don't request cache
    assert(inst_cache_rmask === 4'b0000)
        else $display("cache request sent unnecessarily");

    @(negedge clk)

    fetch = 1'b0;

endtask

task read_miss(
    input logic [31:0] addr,
    input logic [255:0] cacheline,
    input logic [31:0] expected_inst
);

    // send out request
    @(negedge clk);
    fetch = 1'b1;
    pc_req = addr;

    // wait
    #1;

    // ensure cache request
    assert(inst_cache_rmask !== 4'b0000)
        else $display("didn't make cache request on miss");

    // latency
    repeat (3) @(negedge clk);

    // simulate cache
    inst_cache_rdata = cacheline;
    inst_cache_resp = 1'b1;

    // wait for lb to update
    @(posedge clk);
    #1;

    // check response
    assert(lb_resp === 1'b1)
        else $display("lb did not respond after cache");

    // check for correct inst
    assert(inst_out === expected_inst)
        else $display("wrong instruction: expected %h, got %h",
                      expected_inst, inst_out);

    @(negedge clk);
    inst_cache_resp = 1'b0;
    fetch = 1'b0;

endtask

initial begin

    // init
    fetch = 1'b0;
    pc_req = '0;
    inst_cache_resp = 1'b0;
    inst_cache_rdata = '0;

    wait(rst == 1'b0);

    // 1st test, miss and fill linebuffer
    read_miss(
        32'h00001000,
        {
            32'h00000008,
            32'h00000007,
            32'h00000006,
            32'h00000005,
            32'h00000004,
            32'h00000003,
            32'h00000002,
            32'h00000001
        },  
        32'h00000001
    );

    // read same instruction, hit
    read_hit(32'h00001000, 32'h00000001);

    // hit next inst
    read_hit(32'h00001004, 32'h00000002);

    // hit middle inst
    read_hit(32'h00001010, 32'h00000005);

    // hit last inst
    read_hit(32'h0000101C, 32'h00000008);

    // new cacheline
    read_miss(
        32'h00001020,
        {
            32'h00000010,
            32'h0000000F,
            32'h0000000E,
            32'h0000000D,
            32'h0000000C,
            32'h0000000B,
            32'h0000000A,
            32'h00000009
        },
        32'h00000009
    );

     // test new cacheline in lb 
    read_hit(32'h00001024, 32'h0000000A);
    read_hit(32'h0000103C, 32'h00000010);

    $display("all tests passed!");
    $finish;

end