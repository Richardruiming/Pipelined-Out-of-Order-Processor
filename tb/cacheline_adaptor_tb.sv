module cacheline_adaptor_tb;

    logic           clk = 1'b0;
    logic           rst;
    logic           dram_read;
    logic [63:0]    dram_rdata;
    logic           adaptor_resp;
    logic [255:0]   adaptor_rdata;

    always #5 clk = ~clk;

    cacheline_adaptor dut (.*);

    initial begin
        rst        = 1'b1;
        dram_read  = 1'b0;
        dram_rdata = '0;
        repeat (2) @(negedge clk);
        rst = 1'b0;

        @(negedge clk);
        dram_read = 1'b1;
        @(negedge clk);
        dram_read  = 1'b0;
        dram_rdata = 64'h1111_1111_1111_1111;
        @(negedge clk);
        dram_rdata = 64'h2222_2222_2222_2222;
        @(negedge clk);
        dram_rdata = 64'h3333_3333_3333_3333;
        @(negedge clk);
        dram_rdata = 64'h4444_4444_4444_4444;
        @(negedge clk);

        if (adaptor_rdata === {64'h4444_4444_4444_4444, 64'h3333_3333_3333_3333,
                               64'h2222_2222_2222_2222, 64'h1111_1111_1111_1111})
            $display("PASS: rdata = %h", adaptor_rdata);
        else
            $display("FAIL: rdata = %h", adaptor_rdata);

        $finish;
    end

endmodule
