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

    if (adaptor_rdata === {64'h4444_4444_4444_4444, 64'h3333_3333_3333_3333, 64'h2222_2222_2222_2222, 64'h1111_1111_1111_1111}) begin
        // $display("PASS: rdata = %h", adaptor_rdata);
        $display("%c[1;32mPASS: rdata = %h%c[0m", 27, adaptor_rdata, 27);
        $display("%c[1;32mOne more green line for my mental health lol%c[0m", 27, 27);
        // $display("%c[1;32m[SUCCESS] This is a green success message!%c[0m", 27, 27);
    end else
        $display("%c[1;31mFAIL: rdata = %h%c[0m", 27, adaptor_rdata, 27); // guys y'all can copy this as a template for you testbench

    $finish;
end
