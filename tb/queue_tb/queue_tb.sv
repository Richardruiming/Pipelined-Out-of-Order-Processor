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