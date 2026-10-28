// NEW TEST ONLY: included inside tb_wrapper. No changes to original top_tb.
// CPU drives fetch/PC; this TB controls only the future decoder's pop.
dram_if dram(.clk(clk), .rst(rst));
mon_itf #(.CHANNELS(`RVFI_CHANNELS)) mon_itf(.clk(clk), .rst(rst));
monitor #(.CHANNELS(`RVFI_CHANNELS)) monitor(.mon_itf(mon_itf));
logic consumer_pop = 1'b0;
cpu dut (
    .clk(clk), .rst(rst), .dram_addr(dram.addr),
    .dram_read(dram.read), .dram_write(dram.write), .dram_wdata(dram.wdata),
    .dram_ready(dram.ready), .dram_raddr(dram.raddr),
    .dram_rdata(dram.rdata), .dram_rvalid(dram.rvalid)
);
memory_model memory_model (
    .clk(clk), .dram_clk(dram_clk), .rst(rst), .dram_if(dram.dram)
);

// program.hex is generated from the same ELF loaded by the memory model.
// This range covers the 4-KiB ooo_test.s text segment at AAAAA000.
localparam int BASE_WORD = 32'h2aaaa800;
logic [31:0] expected [BASE_WORD:BASE_WORD+1023];
int produced = 0;
int consumed = 0;
int memory_reads = 0;
int hit_cycles = 0;
logic last_push = 1'b0;
logic [31:0] last_pc = '0;
int saved_produced, saved_reads, saved_hits;
logic [31:0] paused_pc, paused_data;

always @(posedge clk) begin
    if (rst) begin
        produced = 0;
        consumed = 0;
        memory_reads = 0;
        hit_cycles = 0;
        last_push = 1'b0;
        last_pc = '0;
    end else begin
        if (mon_itf.error != 0 || dram.error != 0)
            $fatal(1, "[CP1] monitor or memory error");
        if ($isunknown({dut.fetch, dut.lb_resp, dut.inst_queue_push,
                        dut.inst_queue_full, dut.inst_queue_empty, dram.read}))
            $fatal(1, "[CP1] unknown control signal after reset");
        // Observe the existing handshake; do not add a DRAM buffer to the CPU.
        // If this trips, ready handling is a real limitation, not a test pass.
        if (dram.read && !dram.ready)
            $fatal(1, "[CP1] existing CPU issued a read while ready=0");
        if (dram.read && dram.ready) begin
            if (dram.addr !== 32'hAAAAA000 + 32'(32 * memory_reads))
                $fatal(1, "[CP1] duplicate or unexpected DRAM request addr=%h", dram.addr);
            memory_reads++;
        end
        if (last_push && !dut.inst_queue_full &&
            dut.fetch_pc[31:5] == last_pc[31:5]) begin
            if (dut.inst_queue_push !== 1'b1)
                $fatal(1, "[CP1] bubble within a resident cacheline");
            if (dut.inst_cache_rmask !== 4'b0)
                $fatal(1, "[CP1] cache request on linebuffer hit");
            hit_cycles++;
        end
        if (consumer_pop && !dut.inst_queue_empty) begin
            if (dut.inst_queue_dout !== expected[BASE_WORD + consumed])
                $fatal(1, "[CP1] queue output index=%0d expected=%h got=%h",
                       consumed, expected[BASE_WORD + consumed], dut.inst_queue_dout);
            consumed++;
        end
        if (dut.inst_queue_push) begin
            if (produced >= 256 || dut.inst_queue_full)
                $fatal(1, "[CP1] unexpected push or test exceeded reference range");
            if (dut.fetch_pc !== 32'hAAAAA000 + 32'(4 * produced))
                $fatal(1, "[CP1] skipped or repeated PC: %h", dut.fetch_pc);
            if ($isunknown(expected[BASE_WORD + produced]) ||
                dut.fetched_inst !== expected[BASE_WORD + produced])
                $fatal(1, "[CP1] fetch index=%0d expected=%h got=%h",
                       produced, expected[BASE_WORD + produced], dut.fetched_inst);
            produced++;
        end
        last_push = dut.inst_queue_push;
        last_pc = dut.fetch_pc;
        #1;
        if (dut.inst_queue_empty !== (produced == consumed) ||
            dut.inst_queue_full !== (produced - consumed == 16))
            $fatal(1, "[CP1] queue full/empty does not match accepted transactions");
    end
end

task automatic wait_full();
    int cycles;
    cycles = 0;
    while (dut.inst_queue_full !== 1'b1 && cycles < 5000) begin
        @(negedge clk);
        #1;
        cycles++;
    end
    if (dut.inst_queue_full !== 1'b1) $fatal(1, "[CP1] timeout filling queue");
endtask

initial begin
    // Only the future decoder's pop is controlled by the TB. No fetch/PC force.
    force dut.inst_queue_pop = consumer_pop;
    $readmemh("program.hex", expected);
    if (expected[BASE_WORD] !== 32'h00a00093)
        $fatal(1, "[CP1] run with the original tests/ooo_test.s");
    wait (rst == 1'b0);
    @(negedge clk);
    #1;
    if (dut.fetch_pc !== 32'hAAAAA000)
        $fatal(1, "[CP1] wrong reset PC");

    wait_full();
    if (produced != 16 || consumed != 0 || memory_reads != 2 || hit_cycles < 14)
        $fatal(1, "[CP1] unexpected initial fill counts");
    $display("[CP1] PASS: reset PC, two lines, 1 instruction/cycle hits");

    paused_pc = dut.fetch_pc;
    paused_data = dut.inst_queue_dout;
    saved_produced = produced;
    saved_reads = memory_reads;
    repeat (5) begin
        @(negedge clk);
        #1;
        if (dut.fetch !== 1'b0 || dut.fetch_pc !== paused_pc ||
            dut.inst_queue_dout !== paused_data || produced != saved_produced ||
            memory_reads != saved_reads)
            $fatal(1, "[CP1] CPU did not stop while queue was full");
    end
    $display("[CP1] PASS: internal queue full stalls fetch and PC");

    begin
        int cycles;
        cycles = 0;
        while (consumed < 64 && cycles < 5000) begin
            @(negedge clk);
            consumer_pop = (cycles % 3 != 0);
            @(posedge clk);
            #2;
            cycles++;
        end
        if (consumed < 64) $fatal(1, "[CP1] timeout draining queue");
    end
    @(negedge clk);
    consumer_pop = 1'b0;
    wait_full();
    saved_hits = hit_cycles;
    $display("[CP1] PASS: %0d queue outputs, %0d accepted fetches, %0d hit cycles",
             consumed, produced, saved_hits);

    // Full queue means no fetch is outstanding. Reset and refill from the start.
    @(negedge clk);
    rst = 1'b1;
    repeat (3) @(negedge clk);
    rst = 1'b0;
    wait_full();
    if (produced != 16 || consumed != 0 || memory_reads != 2)
        $fatal(1, "[CP1] reset/refill failed");
    $display("[CP1] PASS: reset clears queue and restarts PC/cache");
    $display("[CP1] FRONTEND ALL TESTS PASS");
    $finish;
end

`include `RVFI_REFERENCE_FILE
