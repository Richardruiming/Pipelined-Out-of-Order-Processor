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


logic clk;
logic rst;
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

task automatic one_push_inst();

    din = 32'hFFFFFFFF;
    @(negedge clk);
    push = 1'b1;
    @(negedge clk);
    push = 1'b0;

    $display("pushed FFFFFFFF into queue");

endtask

task automatic check_contents();

    @(negedge clk);
    pop = 1'b1;
    @(negedge clk);
    pop = 1'b0;

    if(dout != 32'hFFFFFFFF) begin
        $display("value of empty: %h\n", dut.empty);
        $fatal(0, "pop does not match push, value: %h", pop);
    end

endtask

initial begin

    wait(rst == 1'b0);

    one_push_inst();

    @(negedge clk);
    #10;

    check_contents();

    $finish;
end