    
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
    logic [255:0] first_read;

    task automatic icache_read(input logic [31:0] addr, output logic [255:0] data);
        int cycles = 0;
        @(negedge clk);
        dut.fetch_pc                = addr;
        dut.instruction_cache_rmask = 4'b1111;

        while (!dut.instruction_cache_resp && cycles < 1000) begin
            @(negedge clk);
            cycles++;
        end
        
        if (cycles >= 1000) begin
            $display("%c[1;31m[ICACHE TEST] TIMEOUT waiting for ufp_resp, addr = %h%c[0m", 27, addr, 27);
            $finish;
        end
        data = dut.instruction_cache_rdata;
        @(negedge clk);
        dut.instruction_cache_rmask = 4'b0000;
    endtask

    initial begin
        dut.fetch_pc                = 32'hAAAAA000;
        dut.instruction_cache_rmask = 4'b0000;
        wait (rst == 1'b0);

        // test 1: cold miss, goes through the adaptor to the memory model
        icache_read(32'hAAAAA000, first_read);
        $display("[ICACHE TEST] miss read @AAAAA000 rdata = %h", first_read);

        // test 2: same address again, should hit and return the same line
        begin
            logic [255:0] second_read;
            icache_read(32'hAAAAA000, second_read);
            if (second_read === first_read)
                $display("%c[1;32m[ICACHE TEST] PASS: hit matches miss, rdata = %h%c[0m", 27, second_read, 27);
            else
                $display("%c[1;31m[ICACHE TEST] FAIL: hit = %h, miss = %h%c[0m", 27, second_read, first_read, 27);
        end

        $finish;
    end
    // ---- end icache unit test ----

    always @(posedge clk) begin
        if (mon_itf.halt) begin
            $finish;
        end
        if (mon_itf.error != 0 || dram.error != 0) begin
            $fatal;
        end
    end

    `include `RVFI_REFERENCE_FILE