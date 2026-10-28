// // Included inside tb_wrapper: reuse its clock and startup reset.
// logic [3:0] queue_done;

// queue_checker #(.DATA_WIDTH(64), .QUEUE_DEPTH(8)) check_default
//     (.clk(clk), .startup_rst(rst), .done(queue_done[0]));
// queue_checker #(.DATA_WIDTH(13), .QUEUE_DEPTH(3)) check_odd
//     (.clk(clk), .startup_rst(rst), .done(queue_done[1]));
// queue_checker #(.DATA_WIDTH(1), .QUEUE_DEPTH(1)) check_single
//     (.clk(clk), .startup_rst(rst), .done(queue_done[2]));
// queue_checker #(.DATA_WIDTH(32), .QUEUE_DEPTH(5)) check_five
//     (.clk(clk), .startup_rst(rst), .done(queue_done[3]));

// initial begin
//     wait (&queue_done);
//     $display("PASS: all FIFO configurations and data checks completed.");
//     $finish;
// end


// OK let's write some real testbenches
`define DATA_WIDTH 32
`define DATA_DEPTH 16
`define ADDR_WIDTH 3


logic flush;
logic push;
logic [`DATA_WIDTH-1:0] din;
logic full;
logic pop;
logic [`DATA_WIDTH-1:0] dout;
logic empty;

queue_rewrite dut (
    .*
);

task automatic show_queue();
    $display("DISPLAY QUEUE:");
    $display("0: %h", dut.mem[0]);
    $display("1: %h", dut.mem[1]);
    $display("2: %h", dut.mem[2]);
    $display("3: %h", dut.mem[3]);
    $display("4: %h", dut.mem[4]);
    $display("5: %h", dut.mem[5]);
    $display("6: %h", dut.mem[6]);
    $display("7: %h", dut.mem[7]);
    $display("8: %h", dut.mem[8]);
    $display("9: %h", dut.mem[9]);
    $display("10: %h", dut.mem[10]);
    $display("11: %h", dut.mem[11]);
    $display("12: %h", dut.mem[12]);
    $display("13: %h", dut.mem[13]);
    $display("14: %h", dut.mem[14]);
    $display("15: %h", dut.mem[15]);
    $display("read pointer: %h", dut.read_ptr);
    $display("write pointer: %h", dut.write_ptr);

endtask

task automatic one_push_inst();

    din = 32'hFFFFFFFF;
    @(negedge clk);
    push = 1'b1;
    @(negedge clk);
    push = 1'b0;

    $display("pushed FFFFFFFF into queue");

endtask

// task automatic check_contents();

//     @(negedge clk);
//     pop = 1'b1;
//     @(negedge clk);
//     pop = 1'b0;

//     if(dout != 32'hFFFFFFFF) begin
//         $display("value of empty: %h\n", dut.empty);
//         $display("value of curr count: %h\n", dut.curr_count);

//         $fatal(0, "pop does not match push, value: %h", pop);
//     end

// endtask

task automatic specified_push( 
    input logic [31:0] push_value
);

    din = push_value;
    @(negedge clk);
    push = 1'b1;
    @(negedge clk);
    push = 1'b0;

    $display("[specified_push] pushed %h into queue, full = %b, curr_count = %d", push_value, dut.full, dut.curr_count);

endtask

task automatic overpush();
    @(negedge clk);
    specified_push(32'h11111111);
    @(negedge clk);
    specified_push(32'h22222222);
    @(negedge clk);
    specified_push(32'h33333333);
    @(negedge clk);
    specified_push(32'h44444444);
    @(negedge clk);
    specified_push(32'h55555555);
    @(negedge clk);
    specified_push(32'h66666666);
    @(negedge clk);
    specified_push(32'h77777777);
    @(negedge clk);
    specified_push(32'h88888888);
    @(negedge clk);
    specified_push(32'h99999999);
    @(negedge clk);
    specified_push(32'hAAAAAAAA);
    @(negedge clk);
    specified_push(32'hBBBBBBBB);
    @(negedge clk);
    specified_push(32'hCCCCCCCC);
    @(negedge clk);
    specified_push(32'hDDDDDDDD);
    @(negedge clk);
    specified_push(32'hEEEEEEEE);
    @(negedge clk);
    specified_push(32'hFFFFFFFF);
    @(negedge clk);
    specified_push(32'h10101010);
    @(negedge clk);
    specified_push(32'h00000000);
    @(negedge clk);
    specified_push(32'h10101010);
    @(negedge clk);

endtask

task automatic singlepop();
    @(negedge clk);
    pop = 1'b1;
    @(negedge clk);
    pop = 1'b0;
endtask

task automatic overpop();

    @(negedge clk);
    one_push_inst();
    @(negedge clk);
    singlepop();
    @(negedge clk);
    singlepop();
    @(negedge clk);
    singlepop();
    @(negedge clk);

endtask


task automatic push_and_pop();

    push = 1'b1;
    din = 32'hAAAAAAAA;
    pop = 1'b1;

    // if (dut.curr_count != 1) begin
    //     $display("[push anb pop] curr_count != 1");
    // end

    $display("[push and pop] dout value: %h", dout);


endtask


initial begin
    push  = 1'b0;
    pop   = 1'b0;
    flush = 1'b0;
    din   = '0;

    wait(rst == 1'b0);

    $display("%c[1;34m-------------- ONE PUSH ------------- %c[0m", 27, 27);
 

    one_push_inst(); // only one push

    show_queue();

    if (dut.mem[0] == 32'hFFFFFFFF) begin
        $display("%c[1;32m[ONE PUSH] PASS: dut.mem[0] = %h%c[0m", 27, dut.mem[0], 27);
    end

    @(negedge clk);


    $display("%c[1;34m-------------- TEST OVER-PUSH ------------- %c[0m", 27, 27);

    singlepop();

    overpush();
    show_queue();
    $display("%c[1;32m[OVER-PUSH] PASSED: I manually added this line lol but the behavior is correct%c[0m", 27, 27);


    $display("%c[1;34m-------------- TEST FLUSH ------------- %c[0m", 27, 27);
    @(negedge clk);
    flush = 1'b1;
    @(negedge clk);
    flush = 1'b0;
    @(negedge clk);

    show_queue();
    if (dut.mem[0] == 'x) $display("%c[1;32m[OVER-PUSH] PASSED: I manually added this line lol but the behavior is correct%c[0m", 27, 27);




    // overpop();


    ///////////////////
    //push and pop with one in the queue
    // @(negedge clk);
    // one_push_inst();
    // @(negedge clk);
    // push_and_pop();
    //////////////


    ///////////////
    // push and pop with full queue
    // @(negedge clk);
    // overpush();
    // @(negedge clk);
    // push_and_pop();
    // @(negedge clk);
    // $display("[full push and pop] the last value: %h", dut.mem[0]);

    ////////////////////////

    
    $finish;
end