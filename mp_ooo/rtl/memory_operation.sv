module memory_operation
    import rv32i_types::*;
(
    input  logic        clk,
    input  logic        rst,
    input  logic        flush,
    input  logic        in_valid,
    input  instr_pkg    in_pkg,
    input  logic        grant,
    input  logic        store_done, // a store finished writing the dcache at commit
    output logic        busy,       // an operation is waiting for writeback (blocks the memory RS from issuing)
    output instr_pkg    mem_pkg,

    // load port to the dcache: request is held until ld_resp
    output logic [31:0] ld_addr,
    output logic [3:0]  ld_rmask,
    input  logic [31:0] ld_rdata,
    input  logic        ld_resp
);

    logic [31:0] addr;
    logic [1:0]  off;
    instr_pkg    next_pkg;

    logic        ld_wait;        // mem_pkg holds a load whose data has not come back yet (mem_pkg.valid stays 0)
    logic [4:0]  pending_stores; // this counts how many stores havn't finished yet, and we cannot load until then
    logic        take;           // memory stage can accept a new op this cycle
    logic        ld_req;
    logic [1:0]  ld_off;
    logic [31:0] ld_shifted, ld_value;

    assign addr = in_pkg.rs1_v + in_pkg.b; // b holds i_imm (load) or s_imm (store)
    assign off  = addr[1:0];
    assign busy = mem_pkg.valid || ld_wait;
    assign take = !ld_wait && (!mem_pkg.valid || grant);

    always_comb begin
        next_pkg           = in_pkg;
        next_pkg.valid     = in_valid && in_pkg.valid;
        next_pkg.aluout    = '0;
        next_pkg.mem_addr  = {addr[31:2], 2'b00};
        next_pkg.mem_rmask = in_pkg.mem_rmask << off;
        next_pkg.mem_wmask = in_pkg.mem_wmask << off;
        next_pkg.mem_wdata = in_pkg.rs2_v << {off, 3'b000};
        next_pkg.pc_wdata  = in_pkg.pc + 32'd4;
    end

    assign ld_req = ld_wait && (pending_stores == '0);
    assign ld_addr = mem_pkg.mem_addr;
    assign ld_rmask = ld_req ? mem_pkg.mem_rmask : '0;
    assign ld_off = mem_pkg.mem_rmask[0] ? 2'd0 : mem_pkg.mem_rmask[1] ? 2'd1 : mem_pkg.mem_rmask[2] ? 2'd2 : 2'd3;
    assign ld_shifted = ld_rdata >> {ld_off, 3'b000};

    always_comb begin
        unique case (mem_pkg.instr[14:12])
            load_f3_lb:  ld_value = {{24{ld_shifted[7]}},  ld_shifted[7:0]};
            load_f3_lbu: ld_value = {24'b0, ld_shifted[7:0]};
            load_f3_lh:  ld_value = {{16{ld_shifted[15]}}, ld_shifted[15:0]};
            load_f3_lhu: ld_value = {16'b0,                ld_shifted[15:0]};
            default:     ld_value = ld_shifted;            // lw
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst || flush) begin
            mem_pkg        <= '0;
            ld_wait        <= 1'b0;
            pending_stores <= '0;
        end else begin
            // stores finish at ROB commit but loads run at execute, so count stores that
            // have entered this stage but not finished: +1 per store taken, -1 per store_done
            pending_stores <= pending_stores + 5'(take && next_pkg.valid && in_pkg.is_store) - 5'(store_done);

            if (ld_req && ld_resp) begin // data is back: let the load write back
                ld_wait           <= 1'b0;
                mem_pkg.valid     <= 1'b1;
                mem_pkg.aluout    <= ld_value;
                mem_pkg.mem_rdata <= ld_rdata;
            end else if (take) begin
                mem_pkg       <= next_pkg;
                mem_pkg.valid <= next_pkg.valid && !in_pkg.is_load; // a load is not valid until its data is back
                ld_wait       <= next_pkg.valid && in_pkg.is_load;
            end
        end
    end

endmodule
