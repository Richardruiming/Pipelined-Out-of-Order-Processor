dram_if dram(.clk(clk), .rst(rst));
    mon_itf #(.CHANNELS(`RVFI_CHANNELS)) mon_itf(.clk(clk), .rst(rst));
    monitor #(.CHANNELS(`RVFI_CHANNELS)) monitor(.mon_itf(mon_itf));

    cpu dut(
        .clk            (clk),
        .rst            (rst),

        .dram_addr  (dram.addr  ),
        .dram_read  (dram.read  ),
        .dram_write (dram.write ),
        .dram_wdata (dram.wdata ),
        .dram_ready (dram.ready ),
        .dram_raddr (dram.raddr ),
        .dram_rdata (dram.rdata ),
        .dram_rvalid(dram.rvalid)
    );

    memory_model memory_model(
        .clk(clk),
        .dram_clk(dram_clk),
        .rst(rst),

        .dram_if(dram.dram)
    );

    // -------------- icache and cacheline adaptor connection testing  ---------------
    logic [255:0] first_read, second_read;
    int           first_cycles, second_cycles;

    task automatic icache_read(
        input  logic [31:0]  addr,
        output logic [255:0] data,
        output int           cycles
    );
        @(negedge clk);
        dut.inst_cache_addr  = addr;
        dut.inst_cache_rmask = 4'b1111;
        cycles = 0;

        // cache latches the request on the next posedge, resp comes in a later cycle
        @(negedge clk);
        while (!dut.instruction_cache_resp && cycles < 1000) begin
            @(negedge clk);
            cycles++;
        end

        if (cycles >= 1000) begin
            $fatal(0, "[ICACHE TEST] TIMEOUT waiting for ufp_resp, addr = %h", addr);
        end
        data = dut.instruction_cache_rdata;
        $display("[ICACHE TEST] addr %h: resp after %0d extra cycles, rdata = %h", addr, cycles, data);

        // drop the request, otherwise the cache starts another one
        dut.inst_cache_rmask = 4'b0000;
    endtask

    
    task automatic show_queue();
        $display("DISPLAY QUEUE:");
        $display("0: %h", dut.inst_queue.mem[0]);
        $display("1: %h", dut.inst_queue.mem[1]);
        $display("2: %h", dut.inst_queue.mem[2]);
        $display("3: %h", dut.inst_queue.mem[3]);
        $display("4: %h", dut.inst_queue.mem[4]);
        $display("5: %h", dut.inst_queue.mem[5]);
        $display("6: %h", dut.inst_queue.mem[6]);
        $display("7: %h", dut.inst_queue.mem[7]);
        $display("8: %h", dut.inst_queue.mem[8]);
        // $display("read pointer: %h", dut.inst_queue.read_ptr);
        // $display("write pointer: %h", dut.inst_queue.write_ptr);

    endtask
    task automatic run_longer();
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);
        @(negedge clk);


    endtask

    // remember to comment out linebuffer and queue for this test
    // task automatic test_downstream();

    //     // dut.inst_cache_addr  = '0;
    //     // dut.inst_cache_rmask = 4'b0000;

    //     wait (rst == 1'b0);
        
    //     icache_read(32'hAAAAA000, first_read, first_cycles);

    //     if (first_read === 1'bx || first_read == '0)
    //         $fatal(0, "[ICACHE TEST] FAIL: miss returned X or all zeros: %h", first_read);

    //     // second read of the same line should hit
    //     icache_read(32'hAAAAA000, second_read, second_cycles);

    //     if (second_read !== first_read)
    //         $fatal(0, "[ICACHE TEST] FAIL: hit = %h, miss = %h", second_read, first_read);

    //     if (second_cycles >= first_cycles)
    //         $fatal(0, "[ICACHE TEST] FAIL: second read (%0d cycles) was not faster than miss (%0d cycles)",
    //                second_cycles, first_cycles);

    //     $display("%c[1;32m[ICACHE TEST] PASS: hit matches miss, rdata = %h%c[0m", 27, second_read, 27);

    // endtask
    
    task automatic downstream_and_linebuffer();

        int cycles = 0;
        dut.fetch = 1'b0;

        rst = 1'b1;
        @(negedge clk);
        rst = 1'b0;
        @(negedge clk);

        dut.fetch = 1'b1;
        @(negedge clk);
        dut.fetch = 1'b0;
        // @(negedge clk);

        // @(negedge clk);


        
        @(negedge clk);


        // while (!dram.rvalid && cycles < 1000) begin
        //     @(negedge clk);
        //     cycles++;
        // end

        // if (dram.rvalid) begin 
        //     $display("DRAM SNAPSHOT:");
        //     $display("addr = %h", dram.addr);
        //     $display("read = %h", dram.read);
        //     $display("write = %h", dram.write);
        //     $display("wdata = %h", dram.wdata);
        //     $display("ready = %h", dram.ready);
        //     $display("raddr = %h", dram.raddr); 
        //     $display("rdata = %h", dram.rdata);// we did get this value
        //     $display("rvalid = %h", dram.rvalid);
        //     $display("---------------------------");
        // end

        // if (cycles >= 1000) begin
        //     $fatal(0, "[LB TEST] TIMEOUT waiting for lb_resp");
        // end

        wait(dut.instruction_cache_resp == 1'b1);
        $display("icache state: %b",dut.icache.state);


        run_longer();
        $display("[LB TEST] linebuffer data = %h", dut.linebuffer.lb_data);

    endtask


    // task automatic final_test();

    // endtask

    initial begin

        wait (rst == 1'b0);

        #5;
        $display("RESETTED");
        
        // downstream_and_linebuffer();
        // test_downstream();
        @(negedge clk);
        wait(dut.lb_resp == 1'b1);
        @(negedge clk);
        wait(dut.lb_resp == 1'b1);
        @(negedge clk);
        wait(dut.lb_resp == 1'b1);
        @(negedge clk);
        wait(dut.lb_resp == 1'b1);
        @(negedge clk);
        show_queue();
        @(negedge clk);
        show_queue();
        $finish;
    end

    always @(posedge clk) begin
        if (mon_itf.halt) begin
            $finish;
        end
        if (mon_itf.error != 0 || dram.error != 0) begin
            $fatal;
        end
    end

    `include `RVFI_REFERENCE_FILE