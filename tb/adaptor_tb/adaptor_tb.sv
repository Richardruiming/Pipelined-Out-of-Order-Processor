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


    basic_test();

    rst = 1'b1;
    @(negedge clk);
    rst = 1'b0;

    double_read();

    rst = 1'b1;
    #5
    @(negedge clk);
    rst = 1'b0;

    overlapping_read();

    // @(negedge clk);
    // dram_read = 1'b1;
    // @(negedge clk);
    // dram_read  = 1'b0;
    // dram_rdata = 64'h1111_1111_1111_1111;
    // @(negedge clk);
    // dram_rdata = 64'h2222_2222_2222_2222;
    // @(negedge clk);
    // dram_rdata = 64'h3333_3333_3333_3333;
    // @(negedge clk);
    // dram_rdata = 64'h4444_4444_4444_4444;

    // @(negedge clk);

    // if (adaptor_rdata === {64'h4444_4444_4444_4444, 64'h3333_3333_3333_3333, 64'h2222_2222_2222_2222, 64'h1111_1111_1111_1111}) begin
    //     // $display("PASS: rdata = %h", adaptor_rdata);
    //     $display("%c[1;32m[CACHELINE UNIT TEST] PASS: rdata = %h%c[0m", 27, adaptor_rdata, 27);
    //     $display("%c[1;32mOne more green line for my mental health lol%c[0m", 27, 27);
    //     // $display("%c[1;32m[SUCCESS] This is a green success message!%c[0m", 27, 27);
    // end else
    //     $display("%c[1;31m[CACHELINE UNIT TEST] FAIL: rdata = %h%c[0m", 27, adaptor_rdata, 27); // guys y'all can copy this as a template for you testbench

    $finish;
end


task automatic basic_test();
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
        $display("%c[1;32m[CACHELINE UNIT TEST] PASS: rdata = %h%c[0m", 27, adaptor_rdata, 27);
        $display("%c[1;32mOne more green line for my mental health lol%c[0m", 27, 27);
        // $display("%c[1;32m[SUCCESS] This is a green success message!%c[0m", 27, 27);
    end else
        $display("%c[1;31m[CACHELINE UNIT TEST] FAIL: rdata = %h%c[0m", 27, adaptor_rdata, 27); // guys y'all can copy this as a template for you testbench
endtask

task automatic double_read();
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
    dram_read = 1'b1;
    @(negedge clk);
    dram_read  = 1'b0;
    dram_rdata = 64'h5555_5555_5555_5555;
    // $display("[1st Read] adaptor_rdata = %h", adaptor_rdata);
    @(negedge clk);
    dram_rdata = 64'h6666_6666_6666_6666;
    // $display("[2nd Read] adaptor_rdata = %h", adaptor_rdata);

    @(negedge clk);
    dram_rdata = 64'h7777_7777_7777_7777;
    // $display("[3rd Read] adaptor_rdata = %h", adaptor_rdata);
    // $display("cacheline_adaptor state = %0d", dut.state);

    @(negedge clk);
    dram_rdata = 64'h8888_8888_8888_8888;   
    // $display("[4th Read] adaptor_rdata = %h", adaptor_rdata);
    // $display("cacheline_adaptor state = %0d", dut.state);
    // $display("dram_rdata = %h", dut.dram_rdata);


    @(negedge clk); // dude y'all won't believe how much time I spent debugging just because I missed this line



    if (adaptor_rdata === {64'h8888_8888_8888_8888, 64'h7777_7777_7777_7777, 64'h6666_6666_6666_6666, 64'h5555_5555_5555_5555}) begin
        // $display("PASS: rdata = %h", adaptor_rdata);
        $display("%c[1;32m[CACHELINE DOUBLE READ] PASS: rdata = %h%c[0m", 27, adaptor_rdata, 27);
        $display("%c[1;32mOne more green line for my mental health lol%c[0m", 27, 27);
        // $display("%c[1;32m[SUCCESS] This is a green success message!%c[0m", 27, 27);
    end else
        $display("%c[1;31m[CACHELINE DOUBLE READ] FAIL: rdata = %h%c[0m", 27, adaptor_rdata, 27); // guys y'all can copy this as a template for you testbench
endtask


task automatic overlapping_read();
    @(negedge clk);
    dram_read = 1'b1;
    @(negedge clk);
    dram_read  = 1'b0;
    dram_rdata = 64'h1111_1111_1111_1111;
    @(negedge clk);
    dram_rdata = 64'h2222_2222_2222_2222;


    @(negedge clk);
    dram_read = 1'b1;
    @(negedge clk);
    dram_read  = 1'b0;
    dram_rdata = 64'h5555_5555_5555_5555;
    // $display("[1st Read] adaptor_rdata = %h", adaptor_rdata);
    @(negedge clk);
    dram_rdata = 64'h6666_6666_6666_6666;
    // $display("[2nd Read] adaptor_rdata = %h", adaptor_rdata);

    @(negedge clk);
    dram_rdata = 64'h7777_7777_7777_7777;
    // $display("[3rd Read] adaptor_rdata = %h", adaptor_rdata);
    // $display("cacheline_adaptor state = %0d", dut.state);

    @(negedge clk);
    dram_rdata = 64'h8888_8888_8888_8888;   
    // $display("[4th Read] adaptor_rdata = %h", adaptor_rdata);
    // $display("cacheline_adaptor state = %0d", dut.state);
    // $display("dram_rdata = %h", dut.dram_rdata);


    @(negedge clk); // dude y'all won't believe how much time I spent debugging just because I missed this line



    if (adaptor_rdata === {64'h8888_8888_8888_8888, 64'h7777_7777_7777_7777, 64'h6666_6666_6666_6666, 64'h5555_5555_5555_5555}) begin
        // $display("PASS: rdata = %h", adaptor_rdata);
        $display("%c[1;32m[CACHELINE DOUBLE READ] PASS: rdata = %h%c[0m", 27, adaptor_rdata, 27);
        $display("%c[1;32mOne more green line for my mental health lol%c[0m", 27, 27);
        // $display("%c[1;32m[SUCCESS] This is a green success message!%c[0m", 27, 27);
    end else
        $display("%c[1;31m[CACHELINE DOUBLE READ] FAIL: rdata = %h%c[0m", 27, adaptor_rdata, 27); // guys y'all can copy this as a template for you testbench
endtask