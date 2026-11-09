module queue_checker #(
    parameter DATA_WIDTH = 64,
    parameter QUEUE_DEPTH = 8
) (
    input logic clk,
    input logic startup_rst,
    output logic done
);
    logic rst, flush, push, pop, full, empty;
    logic [DATA_WIDTH-1:0] din, dout;
    logic [DATA_WIDTH-1:0] expected[$];
    logic [DATA_WIDTH-1:0] discarded;
    int steps = 0;
    int seed;
    typedef logic [DATA_WIDTH-1:0] data_t;

    queue #(.DATA_WIDTH(DATA_WIDTH), .QUEUE_DEPTH(QUEUE_DEPTH)) dut (.*);

    
    // Check the head against a reference queue, not just full/empty.
    task automatic check_state();
        if (empty !== (expected.size() == 0))
            $fatal(1, "%m step %0d: incorrect empty", steps);
        if (full !== (expected.size() == QUEUE_DEPTH))
            $fatal(1, "%m step %0d: incorrect full", steps);
        if (expected.size() != 0) begin
            if (dout !== expected[0])
                $fatal(1, "%m step %0d: head expected=%h actual=%h",
                       steps, expected[0], dout);
        end else if (dout !== '0)
            $fatal(1, "%m step %0d: empty output must be zero", steps);
    endtask

    task automatic step(input logic want_push, input logic want_pop,
                        input logic [DATA_WIDTH-1:0] value,
                        input logic clear_flush, input logic clear_reset);
        bit accept_pop, accept_push;
        
        // Drive on the falling edge to avoid racing the DUT.
        @(negedge clk);
        check_state();
        push = want_push;
        pop = want_pop;
        din = value;
        flush = clear_flush;
        rst = clear_reset;
        accept_pop = want_pop && (expected.size() != 0);
        accept_push = want_push && ((expected.size() < QUEUE_DEPTH) || accept_pop);
        @(posedge clk);
        if (clear_reset || clear_flush) expected.delete();
        else begin
            if (accept_pop) discarded = expected.pop_front();
            if (accept_push) expected.push_back(value);
        end
        // Check after the clocked updates and clear requests before the next rising edge.
        @(negedge clk);
        push = 1'b0;
        pop = 1'b0;
        flush = 1'b0;
        rst = 1'b0;
        steps++;
        check_state();
    endtask

    initial begin
        done = 1'b0;
        rst = 1'b1;
        flush = 1'b0;
        push = 1'b0;
        pop = 1'b0;
        din = '0;
        seed = 32'h411 + DATA_WIDTH + QUEUE_DEPTH;
        wait (startup_rst == 0);
        step(0, 0, '0, 0, 1);
        step(0, 0, '0, 0, 0);
        step(0, 1, '0, 0, 0); /// rejected empty pop
        step(1, 1, data_t'(42), 0, 0); //  enqueue only
        step(0, 1, '0, 0, 0);
        step(1, 0, '1, 0, 0); // all bits exercised
        step(0, 0, '0, 0, 0); //hold
        step(0, 1, '0, 0, 0);

        for (int round_idx = 0; round_idx < 4; round_idx++) begin
            for (int i = 0; i < QUEUE_DEPTH; i++)
                step(1, 0, data_t'(round_idx * 100 + i), 0, 0);
            step(1, 0, '1, 0, 0); /// rejected full push
            step(1, 1, data_t'(99), 0, 0); //full exchange
            for (int i = 0; i < QUEUE_DEPTH; i++) step(0, 1, '0, 0, 0);
        end

        step(1, 0, '1, 0, 0);
        step(1, 1, '1, 1, 0); //  flush priority
        step(1, 0, '1, 0, 0);
        step(1, 1, '1, 0, 1); // reset priority
        for (int i = 0; i < 1000; i++) begin
           
            // Two random words also exercise the upper half of the 64-bit case.
            step(logic'($random(seed)), logic'($random(seed)),
                 data_t'({$random(seed), $random(seed)}),
                 (i % 97 == 0), (i % 211 == 0));
        end
        repeat (QUEUE_DEPTH) step(0, 1, '0, 0, 0);
        $display("PASS: width=%0d depth=%0d, %0d checked steps",
                 DATA_WIDTH, QUEUE_DEPTH, steps);
        done = 1'b1;
    end
endmodule
