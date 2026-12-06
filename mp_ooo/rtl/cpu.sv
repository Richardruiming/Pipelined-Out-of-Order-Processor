module cpu
import rv32i_types::*;
(
    input   logic               clk,
    input   logic               rst,

    output  logic   [31:0]      dram_addr,
    output  logic               dram_read,
    output  logic               dram_write,
    output  logic   [63:0]      dram_wdata,
    input   logic               dram_ready,

    input   logic   [31:0]      dram_raddr,
    input   logic   [63:0]      dram_rdata,
    input   logic               dram_rvalid

);   
    logic             unused_dram_raddr; // dram_raddr is required by the testbench interface but not needed
    assign unused_dram_raddr = &{1'b0, dram_raddr};
    logic [255:0]     unserialized_data; // output from the cacheline adaptor, input to the instruction cache
    logic [255:0]     instruction_cache_rdata; // output from the instruction cache, input to the cpu
    logic             instruction_cache_resp; 
    logic             fetch;
    logic [31:0]      inst_cache_addr;
    logic [3:0]       inst_cache_rmask; 
    logic [31:0]      fetch_pc;
    logic [31:0]      fetched_inst; // this will be our actual fetch result 
    logic             cacheline_adaptor_resp;
    logic             lb_resp;
    logic             flush;
    logic             inst_queue_push;
    // logic [31:0]      inst_queue_din;
    logic             inst_queue_full;
    logic             inst_queue_pop;
    logic [166:0]     inst_queue_dout; // {pred_idx [5:0], pred_target[31:0], pred_taken, order[63:0], pc[31:0], inst[31:0]}
    logic             fetch_pred_taken;
    logic [31:0]      fetch_pred_target;
    logic             inst_queue_empty;
    logic             inst_queue_valid;
    logic             imem_pending; // 1 if we have a pending fetch, 0 else 
    logic   [31:0]    rd_v;
    logic   [4:0]     rs1_s, rs2_s, rd_s;
    logic   [31:0]    rs1_v, rs2_v;
    logic             regf_we;
    logic             stall;
    logic   [63:0]    order; // keep consistent with instr_pkg
    logic             read_free, write_free;
    logic   [5:0]     free_reg, write_reg;
    logic             free_list_empty;
    logic             rob_full, rob_empty, rob_pop, rob_wb, rob_push;
    logic   [3:0]     rob_tail_idx, wb_rob_idx;
    logic             prf_we;
    logic   [31:0]    prd_v;
    logic   [5:0]     prs1_s, prs2_s, prd_s;
    logic   [31:0]    prs1_v, prs2_v;
    logic             prs1_ready, prs2_ready;
    
    rob_entry          rob_din, rob_dout;
    instr_pkg          decode_pkg, rename_pkg, rename_comb_pkg, dispatch_pkg, execute_pkg_in;

    // reservation station -> execute
    logic              broadcast_valid;
    logic              rename_valid;
    logic [5:0]        broadcast_reg;
    logic              rs_in_valid;
    instr_pkg          rs_instr_in, rs_instr_out;
    logic              rs_empty, rs_full, rs_out_valid;
    logic              mem_rs_full;
    instr_pkg          execute_pkg;

    instr_pkg          mem_rs_out, mem_op_in, mem_pkg, wb_pkg;
    logic              mem_rs_out_valid;
    logic [31:0]       mprs1_v, mprs2_v;
    logic              mem_grant, mem_busy;


    // commit 
    logic       rrat_we; 
    logic [4:0] rrat_rd_addr;
    logic [5:0] rrat_rd_paddr;
    logic [5:0] old_preg;

    logic needs_phys_reg;
    logic stall_rob, stall_rs, stall_free;

    // mul/div signals
    logic mul_div_rs_full;
    logic mul_div_rs_out_valid;
    instr_pkg mul_div_rs_out;

    logic mul_div_busy;
    logic mul_div_result_valid;
    logic mul_div_grant;
    instr_pkg mul_div_pkg;

    instr_pkg mul_div_pkg_in;

    logic [31:0] m_rs1_v, m_rs2_v;

    // icache to selector 
    logic [31:0]  ic_dfp_addr;
    logic         ic_dfp_read;
    logic [255:0] ic_dfp_rdata;
    logic         ic_dfp_resp;

    // dcache to selector 
    logic [31:0]  dc_dfp_addr;
    logic         dc_dfp_read;
    logic         dc_dfp_write;
    logic [255:0] dc_dfp_wdata;
    logic [255:0] dc_dfp_rdata;
    logic         dc_dfp_resp;
    logic         dc_ufp_resp;

    // selector to adaptor 
    logic [31:0]  arb_addr;
    logic         arb_read;
    logic         arb_write;
    logic [255:0] arb_wdata;
    logic [255:0] arb_rdata;
    logic         arb_resp;
    logic         arb_ready;

    // commit-time store -> dcache
    logic [31:0]  st_addr, st_wdata, ld_addr, ld_rdata;
    logic [3:0]   st_wmask, ld_rmask;
    logic         store_done;

    logic         branch_flush;
    logic [31:0]  redirect_pc;
    logic [5:0] committed_map [0:31];

    // branch predictor logic
    logic [5:0]  bp_prediction_idx;
    logic [5:0]  bp_update_idx;
    
    logic        bp_update_taken, bp_update_en;
    logic        branch_prediction; // 1 means taken, 0 means not taken, driven by branch predictor
    logic        is_jal, is_jalr, is_br; 
    logic bp_prediction_valid;
    logic bp_update_ready;
    logic bp_init_done;

    // btb signals
    logic        btb_hit;
    logic [31:0] btb_target;

    logic        btb_update_en;
    logic [31:0] btb_update_pc;
    logic [31:0] btb_update_target;

    assign is_br  = (fetched_inst[6:0] == 7'b1100011); // this is kinda sketchy but I think we need to 
    assign is_jal = (fetched_inst[6:0] == 7'b1101111); // get is_br and is_jal from fetch stage 
    assign is_jalr = (fetched_inst[6:0] == 7'b1100111);

    // update bimodal predictor if we pop a branch from ROB
    // update taken variable and pc with data from poppped rob entry                                 
    assign bp_update_taken = rob_dout.branch_taken; 
    assign bp_update_en = rob_pop && (rob_dout.op_type == ex_branch);
    assign bp_update_idx = rob_dout.predicted_branch_idx;

    // update btb
    assign btb_update_en = rob_pop && rob_dout.branch_taken && (rob_dout.op_type == ex_branch || rob_dout.op_type == ex_jal || rob_dout.op_type == ex_jalr);
    assign btb_update_pc = rob_dout.pc;
    assign btb_update_target = rob_dout.pc_wdata;

    assign inst_queue_pop = !inst_queue_empty && !stall; 
    assign inst_queue_valid = !inst_queue_empty;

    // rob_push essentially tells us we have a valid instruction ready to be acted on
    // we now use pob_push to sync up RAT, ROB, and free list so they are in sync
    // that way, insrucitons in ROB match with current allocations in rat
    assign rob_push = decode_pkg.valid && !stall && !rob_full && !flush && !rst; 

    // get next free reg ONLY on rob push signal and when dest reg is real and written to
    assign read_free = rob_push && decode_pkg.regf_we && (decode_pkg.rd_s != 5'd0); 

    // use this for stalling logic 
    assign needs_phys_reg = decode_pkg.valid && decode_pkg.regf_we && (decode_pkg.rd_s != 5'd0);

    assign stall_rob = rob_full; // stall rob if it is full
    assign stall_free = needs_phys_reg && free_list_empty; // stall if no avail. phys registers 
    assign stall_rs = (decode_pkg.is_alu_operation && rs_full) || 
                      (decode_pkg.is_memory_operation && mem_rs_full) ||
                      ((decode_pkg.is_mul || decode_pkg.is_div) && mul_div_rs_full); // stall if res. station full

    assign stall = stall_rob || stall_free || stall_rs; 

    // This would be something we can optimize later. I was trying to see if we can add a new compare logic
    // that checks if the target pc is the same with the next one to be executed, but it can be difficult
    // because everything is out of order. i'm thinking we can look into ROB, but we can leave that for later
    // as like an optimization

    // now we just flush if commit is a branch taken inst.
    assign flush = branch_flush;

    // fill in the next rob entry to be pushed in
    always_comb begin 
        rob_din = '0; // default
        rob_din.valid = rename_comb_pkg.valid;
        rob_din.complete = 1'b0;
        rob_din.pc = rename_comb_pkg.pc;
        rob_din.rd_addr = rename_comb_pkg.rd_s;
        rob_din.rd_paddr = rename_comb_pkg.prd;
        rob_din.regf_we = rename_comb_pkg.regf_we;
        rob_din.op_type = rename_comb_pkg.op_ex;
        rob_din.instr = rename_comb_pkg.instr;
        rob_din.rs1_s = rename_comb_pkg.uses_rs1 ? rename_comb_pkg.rs1_s : 5'd0;
        rob_din.rs2_s = rename_comb_pkg.uses_rs2 ? rename_comb_pkg.rs2_s : 5'd0;
        rob_din.predicted_branch_taken  = rename_comb_pkg.predicted_branch_taken;
        rob_din.predicted_branch_target = rename_comb_pkg.predicted_branch_target;
        rob_din.predicted_branch_idx = rename_comb_pkg.predicted_branch_idx;
    end

    // result info captured into the ROB when an instruction finishes execute (used for RVFI at commit)
    rob_entry rob_wb_din;
    always_comb begin
        rob_wb_din = '0;
        rob_wb_din.rs1_v = wb_pkg.uses_rs1 ? wb_pkg.rs1_v : 32'd0;
        rob_wb_din.rs2_v = wb_pkg.uses_rs2 ? wb_pkg.rs2_v : 32'd0;
        rob_wb_din.rd_wdata = (wb_pkg.regf_we && wb_pkg.rd_s != 5'd0) ? wb_pkg.aluout : 32'd0;
        rob_wb_din.pc_wdata = wb_pkg.pc_wdata;
        rob_wb_din.mem_addr = wb_pkg.mem_addr;
        rob_wb_din.mem_rmask = wb_pkg.mem_rmask;
        rob_wb_din.mem_wmask = wb_pkg.mem_wmask;
        rob_wb_din.mem_rdata = wb_pkg.mem_rdata;
        rob_wb_din.mem_wdata = wb_pkg.mem_wdata;
        rob_wb_din.branch_taken  = wb_pkg.branch_taken;
        rob_wb_din.branch_target = wb_pkg.branch_target;
        rob_wb_din.branch_order  = wb_pkg.branch_order;
    end

    assign prs1_s = rs_instr_out.prs_1; // operand sources for inst leavin res. station
    assign prs2_s = rs_instr_out.prs_2;

    always_comb begin // assign readiness to reservation station
        dispatch_pkg = rename_pkg;
        dispatch_pkg.prs1_ready = prs1_ready;
        dispatch_pkg.prs2_ready = prs2_ready;
    end

    always_comb begin // assign operand values from prf 
        execute_pkg_in = rs_instr_out;
        execute_pkg_in.rs1_v = prs1_v;
        execute_pkg_in.rs2_v = prs2_v;
    end

    always_comb begin // mul/div package 
        mul_div_pkg_in = mul_div_rs_out;
        mul_div_pkg_in.rs1_v = m_rs1_v;
        mul_div_pkg_in.rs2_v = m_rs2_v;
    end

    rob rob (
        .clk(clk),
        .rst(rst),
        .flush(flush),

        .push(rob_push),
        .din(rob_din),
        .full(rob_full),
        .pop(rob_pop),
        .dout(rob_dout),
        .empty(rob_empty),

        .tail_idx(rob_tail_idx),
        .wb(rob_wb),
        .wb_rob_idx(wb_rob_idx),
        .wb_din(rob_wb_din)

    );

    branch_predictor bp(
        .clk(clk),
        .rst(rst),
        .branch_prediction(branch_prediction),
        .prediction_idx(bp_prediction_idx),
        .update_en(bp_update_en),
        .update_idx(bp_update_idx),
        .update_taken(bp_update_taken),
        .pc(fetch_pc), // predict on fetch, we use hardcode opcode to compare during this stage too
        .prediction_valid(bp_prediction_valid),
        .update_ready(bp_update_ready),
        .init_done(bp_init_done)
    );
    
    btb btb(
        .clk(clk),
        .rst(rst),
        .pc(fetch_pc),
        .btb_hit(btb_hit),
        .btb_target(btb_target),
        .update_en(btb_update_en),
        .update_pc(btb_update_pc),
        .update_target(btb_update_target)
    );

    free_list available_rename (
        .*,
        .empty(free_list_empty)
    );

    // it goes, dcache or icache -> cache selector -> adaptor -> dram 
    cacheline_adaptor adaptor(
        .clk(clk),
        .rst(rst),

        .adaptor_addr  (arb_addr),
        .adaptor_read  (arb_read),
        .adaptor_write (arb_write),
        .adaptor_wdata (arb_wdata),
        .adaptor_rdata (arb_rdata),
        .adaptor_resp  (arb_resp),
        .adaptor_ready (arb_ready),

        .dram_addr     (dram_addr),
        .dram_read     (dram_read),
        .dram_write    (dram_write),
        .dram_wdata    (dram_wdata),
        .dram_ready    (dram_ready),
        .dram_rdata    (dram_rdata),
        .dram_rvalid   (dram_rvalid)
    );

    cache_selector selector (
        .clk(clk),
        .rst(rst),

        .ic_addr  (ic_dfp_addr),
        .ic_read  (ic_dfp_read),
        .ic_rdata (ic_dfp_rdata),
        .ic_resp  (ic_dfp_resp),

        .dc_addr  (dc_dfp_addr),
        .dc_read  (dc_dfp_read),
        .dc_write (dc_dfp_write),
        .dc_wdata (dc_dfp_wdata),
        .dc_rdata (dc_dfp_rdata),
        .dc_resp  (dc_dfp_resp),

        .arb_addr  (arb_addr),
        .arb_read  (arb_read),
        .arb_write (arb_write),
        .arb_wdata (arb_wdata),
        .arb_rdata (arb_rdata),
        .arb_resp  (arb_resp),
        .arb_ready (arb_ready)
    );


    instruction_cache icache(
        .clk(clk),
        .rst(rst),

        .ufp_addr(inst_cache_addr),
        .ufp_rmask(inst_cache_rmask),
        .ufp_wmask(4'b0000), 
        .ufp_rdata(instruction_cache_rdata),   // output port, to the cpu
        .ufp_wdata('0),
        .ufp_resp(instruction_cache_resp),     // output port

        .dfp_addr  (ic_dfp_addr), // addr to read
        .dfp_read  (ic_dfp_read), // indicate a read
        .dfp_write (),
        .dfp_rdata (ic_dfp_rdata), // returned rdata 
        .dfp_wdata (),
        .dfp_resp  (ic_dfp_resp) // resp from cache 
    );

    data_cache dcache(
        .clk(clk),
        .rst(rst),

        .ufp_addr  ((|st_wmask) ? st_addr : ld_addr),
        .ufp_rmask (ld_rmask),
        .ufp_wmask (st_wmask),
        .ufp_wdata (st_wdata),
        .ufp_rdata (ld_rdata),
        .ufp_resp  (dc_ufp_resp),
       
        .dfp_addr  (dc_dfp_addr),
        .dfp_read  (dc_dfp_read),
        .dfp_write (dc_dfp_write),
        .dfp_rdata (dc_dfp_rdata),
        .dfp_wdata (dc_dfp_wdata),
        .dfp_resp  (dc_dfp_resp)
    );

    // linebuffer sits IN BETWEEN cpu and cache 
    linebuffer #(
        .PREFETCH_DISTANCE(1) // IPC drops when we prefetch more than 1 line ahead
    ) linebuffer (
        .clk(clk),
        .rst(rst),

        .flush(flush),
        .fetch(fetch),
        .pc_req(fetch_pc), // pc (instruction addr)
        .inst_out(fetched_inst), // fetched inst.
        .lb_resp(lb_resp),
        
        .inst_cache_rdata(instruction_cache_rdata),  // talk to cache 
        .inst_cache_resp(instruction_cache_resp),
        .inst_cache_addr(inst_cache_addr),
        .inst_cache_rmask(inst_cache_rmask)
    );

    queue_rewrite #(
        .DATA_WIDTH(167), // [31:0] instruction, [63:32] pc, [127:64] order, [128] predicted taken, [160:129] predicted target, [166:161] pred idx
        .QUEUE_DEPTH(16),
        .ADDR_WIDTH(4)
    ) inst_queue(
        .clk(clk),
        .rst(rst),
        .flush(flush),
        .push(inst_queue_push),
        .din({bp_prediction_idx, fetch_pred_target, fetch_pred_taken, order, fetch_pc, fetched_inst}),

        .full(inst_queue_full),
        .pop(inst_queue_pop),
        .dout(inst_queue_dout),
        .empty(inst_queue_empty)
    );

    reservation_station #(
            .DEPTH(8),
            .DEPTH_ADDR_BIT(3)
        ) alu_reservation (
        .clk             (clk),
        .rst             (rst),
        .stall           (1'b0), // issue/insert never wait on the front-end stall (it would deadlock a full RS)
        .flush           (flush),
        .broadcast_valid (broadcast_valid),
        .broadcast_reg   (broadcast_reg),                            // 32'h00000013 is nop and we skip it so it doesn't fill up the RS
        .issue_hold      (1'b0),
        // .instr_in_valid  (rename_pkg.valid && rename_pkg.is_alu_operation && rename_pkg.instr != 32'h00000013), 
        .instr_in_valid  (rename_pkg.valid && rename_pkg.is_alu_operation), // haven't handled nop in ROB yet 
        .instr_in        (dispatch_pkg),
        .RS_empty        (rs_empty),
        .RS_full         (rs_full),
        .instr_out_valid (rs_out_valid),
        .instr_out       (rs_instr_out)
    );

    reservation_station #(
            .DEPTH(8),
            .DEPTH_ADDR_BIT(3)
        ) mul_div_reservation (
        .clk(clk),
        .rst(rst),
        .stall(1'b0),
        .flush(flush),
        .broadcast_valid(broadcast_valid),
        .broadcast_reg(broadcast_reg),
        .issue_hold(mul_div_busy || mul_div_rs_out_valid),
        .instr_in_valid(rename_pkg.valid && (rename_pkg.is_mul || rename_pkg.is_div)),
        .instr_in(dispatch_pkg),
        .RS_empty(),
        .RS_full(mul_div_rs_full),
        .instr_out_valid(mul_div_rs_out_valid),
        .instr_out(mul_div_rs_out)
    );

    reservation_station #(
            .DEPTH(8),
            .DEPTH_ADDR_BIT(3),
            .IN_ORDER(1)
        ) memory_reservation (
        .clk             (clk),
        .rst             (rst),
        .stall           (1'b0), // issue/insert never wait on the front-end stall (it would deadlock a full RS)
        .flush           (flush),
        .broadcast_valid (broadcast_valid),
        .broadcast_reg   (broadcast_reg),
        .issue_hold      (mem_rs_out_valid || (mem_busy && !mem_grant)), // one memory op in flight at a time
        .instr_in_valid  (rename_pkg.valid && rename_pkg.is_memory_operation), 
        .instr_in        (dispatch_pkg),
        .RS_empty        (),
        .RS_full         (mem_rs_full),
        .instr_out_valid (mem_rs_out_valid),
        .instr_out       (mem_rs_out)
    );

    always_comb begin 
        mem_op_in = mem_rs_out;
        mem_op_in.rs1_v = mprs1_v;
        mem_op_in.rs2_v = mprs2_v;
    end

    // multiplex writeback 
    always_comb begin
        wb_pkg = '0;

        mem_grant = 1'b0;
        mul_div_grant = 1'b0;

        if(execute_pkg.valid) begin
            wb_pkg = execute_pkg;
        end
        else if(mem_pkg.valid) begin
            wb_pkg = mem_pkg;
            mem_grant = 1'b1;
        end
        else if(mul_div_pkg.valid) begin
            wb_pkg = mul_div_pkg;
            mul_div_grant = 1'b1;
        end
    end

    memory_operation memory_stage (
        .clk      (clk),
        .rst      (rst),
        .flush    (flush),
        .in_valid (mem_rs_out_valid),
        .in_pkg   (mem_op_in),
        .grant    (mem_grant),
        .store_done(store_done),
        .busy     (mem_busy),
        .mem_pkg  (mem_pkg),
        .ld_addr  (ld_addr),
        .ld_rmask (ld_rmask),
        .ld_rdata (ld_rdata),
        .ld_resp  (dc_ufp_resp)
    );


    execute execute_stage (
        .clk             (clk),
        .rst             (rst),
        .flush           (flush),
        .stall           (1'b0),
        .instr_out_valid (rs_out_valid),
        .input_pkg       (execute_pkg_in),
        .execute_pkg     (execute_pkg)
    );

    mul_div_unit mul_div_stage(
        .clk(clk),
        .rst(rst),
        .flush(flush),
        .in_valid(mul_div_rs_out_valid),
        .in_pkg(mul_div_pkg_in),
        .grant(mul_div_grant),
        .busy(mul_div_busy),
        .result_pkg(mul_div_pkg)
    );

    decode decode_stage (
        .clk   (clk),
        .rst   (rst),
        .rs1_s (rs1_s),
        .rs2_s (rs2_s),
        .decode_pkg(decode_pkg),
        .instr_queue_dout(inst_queue_dout),
        .stall(stall),
        .flush(flush),
        .instr_valid(inst_queue_valid)
    );

    rename rename_stage (
        .*
    );

    physical_regfile prf( // register file for preg values
        .clk(clk),
        .rst(rst),

        .broadcast_valid(broadcast_valid),
        .renamed_valid(read_free),
        .renamed_reg(free_reg),
        .broadcasted_reg(broadcast_reg),
        .regf_we(prf_we),
        .rd_v(prd_v),
        .rs1_s(prs1_s),
        .rs2_s(prs2_s),
        .rs1_s_ready(rename_pkg.prs_1),
        .rs2_s_ready(rename_pkg.prs_2),
        .rd_s(prd_s),
        .mrs1_s(mem_rs_out.prs_1),
        .mrs2_s(mem_rs_out.prs_2),
        .mrs1_v(mprs1_v),
        .mrs2_v(mprs2_v),
        .rs1_v(prs1_v),
        .rs2_v(prs2_v),
        .mul_rs1_s(mul_div_rs_out.prs_1),
        .mul_rs2_s(mul_div_rs_out.prs_2),
        .mul_rs1_v(m_rs1_v),
        .mul_rs2_v(m_rs2_v),
        .prs1_ready(prs1_ready),
        .prs2_ready(prs2_ready)
    );

    writeback writeback (
        .execute_pkg(wb_pkg),
        .prf_we(prf_we),
        .prd_s(prd_s),
        .prd_v(prd_v),
        .broadcast_valid(broadcast_valid),
        .broadcast_reg(broadcast_reg),
        .rob_wb(rob_wb),
        .rob_wb_idx(wb_rob_idx)
    );

    // logic for storing. This happens when ROB commit the instruction
    logic head_is_store; // this is the ROB head
    assign head_is_store = !rob_empty && rob_dout.valid && rob_dout.complete && (|rob_dout.mem_wmask);
    assign st_addr    = rob_dout.mem_addr;
    assign st_wdata   = rob_dout.mem_wdata;
    assign st_wmask   = head_is_store ? rob_dout.mem_wmask : '0; // our cache looks at the masks to start requesting
    assign store_done = head_is_store && dc_ufp_resp;

    commit commit_stage(
        .rst(rst),
        .store_done(store_done),
        .rob_empty(rob_empty),
        .rob_dout(rob_dout),
        .rob_pop(rob_pop),
        .rrat_we(rrat_we),
        .rrat_rd_addr(rrat_rd_addr),
        .rrat_rd_paddr(rrat_rd_paddr),
        .old_preg(old_preg),
        .write_free(write_free),
        .write_reg(write_reg),
        .branch_flush(branch_flush),
        .branch_target(redirect_pc),
        .bp_update_ready(bp_update_ready)
    );

    // RVFI: one instruction reported per ROB pop (in-order commit)
    logic [63:0] rvfi_order;
    always_ff @(posedge clk) begin
        if (rst) rvfi_order <= '0;
        else if (rob_pop) rvfi_order <= rvfi_order + 64'd1;
    end
    logic        rvfi_valid;
    logic [4:0]  rvfi_rd_addr;
    assign rvfi_valid   = rob_pop;
    assign rvfi_rd_addr = rob_dout.regf_we ? rob_dout.rd_addr : 5'd0;


    logic [31:0] fetch_b_imm, fetch_j_imm;
    assign fetch_b_imm = {{20{fetched_inst[31]}}, fetched_inst[7], fetched_inst[30:25], fetched_inst[11:8], 1'b0};
    assign fetch_j_imm = {{12{fetched_inst[31]}}, fetched_inst[19:12], fetched_inst[20], fetched_inst[30:21], 1'b0};
    
    always_comb begin
        fetch_pred_taken = 1'b0; // default
        fetch_pred_target = fetch_pc + 32'd4;

        if(is_br) begin
            if(branch_prediction) begin // if we predixt taken
                fetch_pred_taken = 1'b1;
                
                if(btb_hit) begin // assign target to btb target if possible 
                    fetch_pred_target = btb_target;
                end
                else begin
                    fetch_pred_target = fetch_pc + fetch_b_imm;
                end
            end
        end

        else if (is_jal) begin // always taken 
            fetch_pred_taken = 1'b1;

            if(btb_hit) begin
                fetch_pred_target = btb_target;
            end
            else begin
                fetch_pred_target = fetch_pc + fetch_j_imm;
            end
        end

        else if(is_jalr) begin
            if(btb_hit) begin
                fetch_pred_taken = 1'b1;
                fetch_pred_target = btb_target;
            end
        end
    end

    assign fetch = !rst && !flush && !inst_queue_full && bp_init_done; // only fetch after predictor inits 
    assign inst_queue_push = lb_resp && fetch && (!is_br || bp_prediction_valid); // only push if we have a new inst. and queue is not full, also can't push on a branch until we get prediciton

    // if reset, set pc to default
    // else, for now, if we push into queue, get next inst.
    always_ff @(posedge clk) begin
        if(rst) begin
            fetch_pc <= 32'hAAAAA000;
            order <= '0;
        end
        else if (flush) begin
            fetch_pc <= redirect_pc; // branch target value
        end
        else begin
            if(inst_queue_push) begin
                fetch_pc <= fetch_pred_target;
                // fetch_pc <= fetch_pc + 4; // keep this until branch predictor is tested
                order <= order + 8'd1;
            end
        end
    end
    
endmodule : cpu