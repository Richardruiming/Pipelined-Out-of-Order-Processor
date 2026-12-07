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

    // logic [31:0] branch_test_pc;
    // logic [31:0] branch_test_predicted_target;
    // logic        branch_test_prediction;
    // branch_predictor #(
    //     .NUM_ENTRIES(8),
    //     .NUM_ENTRIES_width(3)
    // ) bp(
    //     .clk(clk),
    //     .pc(branch_test_pc),
    //     .predicted_branch_target(branch_test_predicted_target),
    //     .branch_prediction(branch_test_prediction),
    //     .rst(rst)
    // );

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
        for (int i = 0; i < dut.inst_queue.QUEUE_DEPTH; i++) begin
            $display("queue[%2d]: order = %3d, pc = %h, inst = %h%s%s", i, dut.inst_queue.mem[i][71:64], 
                dut.inst_queue.mem[i][63:32], dut.inst_queue.mem[i][31:0],
                (i == int'(dut.inst_queue.read_ptr))  ? "  <- head" : "",
                (i == int'(dut.inst_queue.write_ptr)) ? "  <- tail" : "");
        end
    endtask
    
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

        // wait(dut.instruction_cache_resp == 1'b1);
        // $display("icache state: %b",dut.icache.state);


        // repeat (66) @(negedge clk);
        // $display("[LB TEST] linebuffer data = %h", dut.linebuffer.lb_data);

    endtask


    task automatic push_n_times(
        input int num_pushes
    );
        for(int i = 0; i < num_pushes; i++) begin
            @(posedge clk iff dut.inst_queue_push);
            @(negedge clk)
            show_queue();
        end
    endtask

    task automatic backpressure();

        logic [31:0] saved_pc;

        wait(dut.inst_queue_full);

        $display("backpressure, queue is full, pc is: %h", dut.fetch_pc);
        show_queue();

        saved_pc = dut.fetch_pc;

        repeat (20) @(negedge clk);

        $display("backpressure applied, after 20 more cycles pc is: %h", dut.fetch_pc);
        show_queue();

    endtask

    task automatic free_list();
        // for (int i = 0; i < 64; i++) begin
        //     $display("freelist queue entry %d: %d", i, dut.available_rename.mem[i]);
        // end

        dut.read_free = 1'b1;
        @(negedge clk);
        $display("current free_reg: %d, read ptr is at %d, do_pop = %b", dut.free_reg, dut.available_rename.read_ptr, dut.available_rename.do_pop);
        dut.read_free = 1'b0;
        @(negedge clk);
        dut.read_free = 1'b1;
        @(negedge clk);
        $display("current free_reg: %d, read ptr is at %d, do_pop = %b", dut.free_reg, dut.available_rename.read_ptr, dut.available_rename.do_pop);
        dut.read_free = 1'b0;
        @(negedge clk);
        dut.read_free = 1'b1;
        @(negedge clk);
        $display("current free_reg: %d, read ptr is at %d, do_pop = %b", dut.free_reg, dut.available_rename.read_ptr, dut.available_rename.do_pop);
        dut.read_free = 1'b0;
        @(negedge clk);
        dut.read_free = 1'b1;
        @(negedge clk);
        $display("current free_reg: %d, read ptr is at %d, do_pop = %b", dut.free_reg, dut.available_rename.read_ptr, dut.available_rename.do_pop);
        dut.read_free = 1'b0;
        @(negedge clk);

        // for (int i = 0; i < 64; i++) begin
        //     $display("freelist queue entry %d: %d", i, dut.available_rename.mem[i]);
        // end
        

    endtask

    task automatic show_RAT();
    
        repeat (66) @(negedge clk);
        $display("free reg at the moment: %d", dut.free_reg);
        @(negedge clk);
        $display("free reg at the moment: %d", dut.free_reg);
        @(negedge clk);
        $display("free reg at the moment: %d", dut.free_reg);
        @(negedge clk);
        $display("free reg at the moment: %d", dut.free_reg);
        @(negedge clk);
        $display("free reg at the moment: %d", dut.free_reg);
        @(negedge clk);
        $display("free reg at the moment: %d", dut.free_reg);
        $display("Showing Register Alias Table:");
        for (int i = 0; i < 32; i++) begin // let's just use the first 10 for now
            $display("RAT[%d] paddr = %d", i, 
                dut.rename_stage.RAT[i].paddr);
        end


    endtask

    task automatic show_rob();
        
        wait(dut.rob.curr_count >= 4);
        @(negedge clk)
        
        $display("showing ROB: ");

        $display("rob head: %d, tail = %d, count = %d", dut.rob.read_ptr, dut.rob.write_ptr, dut.rob.curr_count);
        for(int i = 0; i < 16; i++) begin
            $display("ROB[%0d]: valid = %b, complete = %b, pc = %h, rd = %0d, prd = %0d, regf_we = %b, op = %s",
            i,
            dut.rob.mem[i].valid,
            dut.rob.mem[i].complete,
            dut.rob.mem[i].pc,
            dut.rob.mem[i].rd_addr,
            dut.rob.mem[i].rd_paddr,
            dut.rob.mem[i].regf_we,
            dut.rob.mem[i].op_type.name());
        end
        
    endtask 

    task automatic reservation_to_alu();

        wait (dut.rename_pkg.valid); 
        repeat (6) @(negedge clk);
        for (int i = 0; i < 32; i++) begin 
        $display("RAT[%d] paddr = %d", i, 
                dut.rename_stage.RAT[i].paddr);
        end
       
        $display("alu reservation station entries: ");
        for (int i = 0; i < dut.alu_reservation.DEPTH; i++) begin
            $display("Entry %d: valid = %b, calculating AR%d/PR%d with source registers r%d and r%d, is_alu_op = %b",
                      i, dut.alu_reservation.RS[i].valid, dut.alu_reservation.RS[i].rd_s, dut.alu_reservation.RS[i].prd ,dut.alu_reservation.RS[i].rs1_s, dut.alu_reservation.RS[i].rs2_s, dut.alu_reservation.RS[i].is_alu_operation);
        end

        $display("memory reservation station entries: ");
        for (int i = 0; i < dut.memory_reservation.DEPTH; i++) begin
            $display("Entry %d: valid = %b, calculating AR%d/PR%d with source registers r%d and r%d, is_memory_op = %b",
                      i, dut.memory_reservation.RS[i].valid, dut.memory_reservation.RS[i].rd_s, dut.memory_reservation.RS[i].prd ,dut.memory_reservation.RS[i].rs1_s, dut.memory_reservation.RS[i].rs2_s, dut.memory_reservation.RS[i].is_memory_operation);
        end

    endtask

    task automatic cpu_snapshot();
        logic [5:0] p;

        $display("============================= CPU SNAPSHOT =================================");
        // $display("------------ FETCH --------------");
        // $display("fetch_pc = %h",dut.fetch_pc);

        // show_queue();

        // $display("------------------ DECODE -------------------");
        // $display("Instruction in decode stage: order = %0d, pc = %h, op = %s",
        //     dut.decode_pkg.order, dut.decode_pkg.pc, dut.decode_pkg.op_ex.name());
        // $display("rd = x%0d (we = %b), rs1 = x%0d (uses = %b), rs2 = x%0d (uses = %b)",
        //     dut.decode_pkg.rd_s, dut.decode_pkg.regf_we, dut.decode_pkg.rs1_s, dut.decode_pkg.uses_rs1,
        //     dut.decode_pkg.rs2_s, dut.decode_pkg.uses_rs2);

        // $display("-------------- RENAME (instruction that just left rename) ---------------");
        // $display("order = %0d, pc = %h,, rob_idx = %0d", dut.rename_pkg.order, dut.rename_pkg.pc, dut.rename_pkg.rob_idx);
        // $display("rd:  x%0d -> p%0d", dut.rename_pkg.rd_s,  dut.rename_pkg.prd);
        // $display("rs1: x%0d -> p%0d (ready = %b)", dut.rename_pkg.rs1_s, dut.rename_pkg.prs_1, dut.prs1_ready);
        // $display("rs2: x%0d -> p%0d (ready = %b)", dut.rename_pkg.rs2_s, dut.rename_pkg.prs_2, dut.prs2_ready);

        $display("------------ RESERVATION STATIONS --------------------");
        $display("alu RS:");
        for (int i = 0; i < dut.alu_reservation.DEPTH; i++) begin
            if (dut.alu_reservation.RS[i].valid) $display("pc = %h, order = %d, writing to PR%d", 
                dut.alu_reservation.RS[i].pc, dut.alu_reservation.RS[i].order, dut.alu_reservation.RS[i].prd);
        end
        $display("mem RS:");
        for (int i = 0; i < dut.memory_reservation.DEPTH; i++) begin
            if (dut.memory_reservation.RS[i].valid) $display("pc = %h, order = %d, writing to PR%d", 
                dut.memory_reservation.RS[i].pc, dut.memory_reservation.RS[i].order, dut.memory_reservation.RS[i].prd);
        end
        // $display("----------- RAT -----------");
        // for (int i = 0; i < 32; i++) begin
        //     p = dut.rename_stage.RAT[i].paddr;
        //     $display("RAT[x%0d] = p%0d, RRAT[x%0d] = p%0d, prf[p%0d] = %h, ready = %b%s",
        //         i, p, i, dut.rename_stage.RRAT[i].paddr, p, dut.prf.data[p], dut.prf.pr_ready[p],
        //         (p != 6'(i)) ? "  (renamed)" : "");
        // end

        // $display("------------ PRF -------------");
        // for (int i = 0; i < 40; i++) begin
        //     $display("p%0d: value = %h, ready = %b", i, dut.prf.data[i], dut.prf.pr_ready[i]);
        // end

        $display("--- ROB (head = %0d, tail = %0d, count = %0d) ---", dut.rob.read_ptr, dut.rob.write_ptr, dut.rob.curr_count);
        for (int i = 0; i < 16; i++) begin
            $display("ROB[%2d]: valid = %b, complete = %b, pc = %h, x%0d -> p%0d, we = %b, op = %s",
                i, dut.rob.mem[i].valid, dut.rob.mem[i].complete, dut.rob.mem[i].pc,dut.rob.mem[i].rd_addr, 
                dut.rob.mem[i].rd_paddr, dut.rob.mem[i].regf_we, dut.rob.mem[i].op_type.name());
        end
        $display("=============================================================");
    endtask

    task automatic test_pready ();

        int count = 0;
        logic [5:0] allocated_reg;

        while(count < 4) begin
            @(negedge clk);

            if(dut.read_free) begin
                allocated_reg = dut.free_reg;
                @(posedge clk);
                @(negedge clk);

                if(dut.prf.pr_ready[allocated_reg] != 1'b0) begin
                    $fatal("[PRF Test] fail, %d reg didn't clear pr_ready bit", allocated_reg);
                end
                $display("[PRF Test] passed, %d reg ready bit cleared", allocated_reg);
                count++;
            end
        end

    endtask

    task automatic test_execute();

        wait(dut.execute_pkg.valid == 1'b1);
        @(negedge clk);

        $display("Instruction = %h", dut.execute_pkg.instr);
        $display("ALU result  = %h", dut.execute_pkg.aluout);
        $display("rs1_v       = %h", dut.execute_pkg.rs1_v);
        $display("rs2_v       = %h", dut.execute_pkg.rs2_v);
        $display("Immediate   = %h", dut.execute_pkg.i_imm);
        $display("ALU op      = %b", dut.execute_pkg.aluop);
        $display("PR source 1 = %d", dut.execute_pkg.prs_1);

    endtask

    task automatic test_writeback();
        logic [5:0] prd;
        logic [3:0] rob_idx;

        wait(dut.execute_pkg.valid == 1'b1);
        @(negedge clk);

        prd = dut.execute_pkg.prd;
        rob_idx = dut.execute_pkg.rob_idx;

        cpu_snapshot();

        $display("Instruction = %h", dut.execute_pkg.instr);
        $display("ALU result  = %h", dut.execute_pkg.aluout);
        $display("rs1_v       = %h", dut.execute_pkg.rs1_v);
        $display("rs2_v       = %h", dut.execute_pkg.rs2_v);
        $display("Immediate   = %h", dut.execute_pkg.i_imm);
        $display("ALU op      = %b", dut.execute_pkg.aluop);
        $display("PR source 1 = %d", dut.execute_pkg.prs_1);

        @(posedge clk);
        @(negedge clk);

        $display("prf[%d] value: %d", prd, dut.prf.data[prd]);
        $display("prf ready: %b", dut.prf.pr_ready[prd]);
        $display("ROB[%0d] complete: %b", rob_idx, dut.rob.mem[rob_idx].complete);
    endtask

    // logic [31:0] dummy_input;
    // task automatic test_branch_predictor();
    //     $display("------------ test branch predictor------------------");
    //     for (integer j = 0; j < 32; j++) begin
    //         dut.bp_update_en = 1'b1;
    //         dut.bp_update_pc = 32'hAAAAA000 + (j * 4);
    //         dut.bp_update_taken = 1'b1;
    //         @(negedge clk);
    //         dut.bp_update_en = 1'b0;
    //         @(negedge clk);
    //     end

    //     repeat(32) @(negedge clk);

    //     for (integer i = 0; i < 32; i++) begin
    //         @(negedge clk);
    //         dut.bp.pc = 32'hAAAAA000 + (i * 4);
    //         @(negedge clk);
    //         $display("at index %0d, pc = %h, predicted branch = %b", i, 32'hAAAAA000 + (i * 4), dut.bp.branch_prediction);
    //     end
        
    // endtask

    initial begin

    //     wait (rst == 1'b0);
    //     @(negedge clk);
    //     $display("RESET");
        // cpu_snapshot();
        
        // downstream_and_linebuffer();
        // test_downstream();
        // @(negedge clk);
        // wait(dut.lb_resp == 1'b1);
        // @(negedge clk);
        // wait(dut.lb_resp == 1'b1);
        // @(negedge clk);
        // wait(dut.lb_resp == 1'b1);
        // @(negedge clk);
        // wait(dut.lb_resp == 1'b1);
        // @(negedge clk);
        // show_queue();
        // @(negedge clk);
        // show_queue();

        // DEMO //
        // push_n_times(2); // fill queue once
        // push_n_times(15); // fill queue rest
        // backpressure(); // apply backpressure
        // free_list();

        // show_rob();
        // show_RAT();
        // show_rob();

        // reservation_to_alu();

        // test_pready();

        // test_execute();

        // test_writeback();

        // @(posedge clk iff dut.rob_pop);
        // @(negedge clk);
        // @(posedge clk iff dut.rob_pop);
        // @(negedge clk);
        // @(posedge clk iff dut.rob_pop);
        // @(negedge clk);
        // @(posedge clk iff dut.rob_pop);
        // @(negedge clk);
        // @(posedge clk iff dut.rob_pop);
        // @(negedge clk);
        // @(posedge clk iff dut.rob_pop);
        // @(negedge clk);

        // cpu_snapshot();
        // test_branch_predictor(); 
        // repeat(3000) @(negedge clk);

        // $finish;
    end

    always @(posedge clk) begin
        if (mon_itf.halt) begin
            $finish;
        end
        if (mon_itf.error != 0 || dram.error != 0) begin
            $fatal;
        end
    end


    longint unsigned pc_cycles, pc_commits, branch_count, branch_misspredict, jal_count, jal_mispredict, jalr_count, jalr_mispredict, flush_count;
    initial begin
        pc_cycles = 0; 
        pc_commits = 0; 
        branch_count = 0; 
        branch_misspredict = 0; 
        jal_count = 0; 
        jal_mispredict = 0;
        jalr_count = 0; 
        jalr_mispredict = 0; 
        flush_count = 0;
    end
    always @(posedge clk) if (!rst) begin
        pc_cycles++;
        if (dut.flush) flush_count++;
        if (dut.rob_pop) begin
            pc_commits++;
            case (dut.rob_dout.op_type)
                // flush and the commit are asserted in the same cycle 
                // so when we get a flush at commit we instantly know which type of mispredict it is
                rv32i_types::ex_branch: begin 
                    branch_count++;   
                    if (dut.branch_flush) branch_misspredict++;   
                end
                rv32i_types::ex_jal:    begin 
                    jal_count++;  
                    if (dut.branch_flush) jal_mispredict++;  
                end
                rv32i_types::ex_jalr:   begin 
                    jalr_count++; 
                    if (dut.branch_flush) jalr_mispredict++; 
                end
            endcase
        end
    end
    final begin
        $display("[BP] cycles=%0d commits=%0d IPC=%0.3f", pc_cycles, pc_commits, real'(pc_commits)/real'(pc_cycles));
        $display("[BRANCH] br happened %0d times and mispredict times %0d (%0.1f%%)", branch_count, branch_misspredict, branch_count? 100.0*branch_misspredict/branch_count: 0.0);
        $display("[JAL] jal happened %0d times and mispredict %0d times(%0.1f%%)", jal_count,  jal_mispredict,  jal_count  ? 100.0*jal_mispredict/jal_count: 0.0);
        $display("[JALR] jalr happened %0d times and mispredict %0d times (%0.1f%%)", jalr_count, jalr_mispredict, jalr_count ? 100.0*jalr_mispredict/jalr_count: 0.0);
    end

    `include `RVFI_REFERENCE_FILE