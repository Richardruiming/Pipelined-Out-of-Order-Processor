// Simple test for rtl/cacheline_adaptor.sv
// This file is `included inside sim/vcs/tb_wrapper.sv, so clk and rst come from the wrapper.
// Pulse dram_read, feed 4 different 64-bit values on 4 cycles, check the 256-bit result.

logic           dram_read;
logic [63:0]    dram_rdata;
logic           adaptor_resp;
logic [255:0]   adaptor_rdata;

cacheline_adaptor dut (
    .clk            (clk),
    .rst            (rst),
    .dram_read      (dram_read),
    .dram_rdata     (dram_rdata),
    .adaptor_resp   (adaptor_resp),
    .adaptor_rdata  (adaptor_rdata)
);

initial begin
    dram_read  = 1'b0;
    dram_rdata = '0;
    wait (rst == 1'b0);

    // cycle 0: request
    @(negedge clk);
    dram_read = 1'b1;

    // cycles 1-4: one 64-bit beat each
    @(negedge clk);
    dram_read  = 1'b0;
    dram_rdata = 64'h1111_1111_1111_1111;
    @(negedge clk);
    dram_rdata = 64'h2222_2222_2222_2222;
    @(negedge clk);
    dram_rdata = 64'h3333_3333_3333_3333;
    @(negedge clk);
    dram_rdata = 64'h4444_4444_4444_4444;

    // let the last beat be latched
    @(negedge clk);

    if (adaptor_rdata === {64'h4444_4444_4444_4444, 64'h3333_3333_3333_3333,
                           64'h2222_2222_2222_2222, 64'h1111_1111_1111_1111})
        $display("PASS: rdata = %h", adaptor_rdata);
    else
        $display("FAIL: rdata = %h", adaptor_rdata);

    $finish;
end
