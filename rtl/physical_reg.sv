module physical_regfile
(
    input   logic           clk,
    input   logic           rst,
    input   logic           regf_we,
    input   logic           broadcast_valid,
    input   logic   [31:0]  rd_v,
    input   logic   [5:0]   rs1_s, rs2_s, rd_s, 
    input   logic   [5:0]   rs1_s_ready, rs2_s_ready, // read ready during rename, but values during dispatch, so make 2 diff. source reg signals 
    input   logic   [5:0]   renamed_reg, // this is the newly renamed register that should be marked as not ready
    input   logic           renamed_valid,
    input   logic   [5:0]   broadcasted_reg, // newly broadcasted register that should be marked as ready
    input   logic   [5:0]   mrs1_s, mrs2_s, // second read port pair from memory operations
    input   logic   [5:0]   mul_rs1_s, mul_rs2_s, // who would have guessed it, another read port for mul/div
    output  logic   [31:0]  rs1_v, rs2_v,
    output  logic   [31:0]  mrs1_v, mrs2_v,
    output  logic   [31:0]  mul_rs1_v, mul_rs2_v,
    output  logic           prs1_ready, prs2_ready // expose rest of cpu to ready signals 
);

    // this is essentially a basic reg file that has 64 entries

            logic   [31:0]  data [64];
            logic           pr_ready[64];

    assign prs1_ready = pr_ready[rs1_s_ready]; // ready outputs
    assign prs2_ready = pr_ready[rs2_s_ready];

    always_ff @(posedge clk) begin
        if (rst) begin
            for (integer i = 0; i < 32; i++) begin
                data[i] <= '0;
                pr_ready[i] <= '1; // the first 32 registers marked as ready or else we are stalled from the first instruction
            end
            for (integer i = 32; i < 64; i++) begin
                data[i] <= '0;
                pr_ready[i] <= '0;
            end
        end else begin
            if (broadcast_valid) pr_ready[broadcasted_reg] <= 1'b1;
            if (renamed_valid) pr_ready[renamed_reg] <= 1'b0; // clear ready signal for newly allocated preg
            if (regf_we && rd_s != 6'd0) begin // don't write to p0 since p0 -> a0
                data[rd_s] <= rd_v;
            end
        end
    end

    // read-during-write bypass. writeback drives this port combinationally off
    // memory_pkg and the array update lands at the end of this cycle, so an
    // instruction reading in decode right now would otherwise see the stale
    // value. cpu.sv forwards producer->consumer distances 1 and 2, and distance
    // 4+ reads a settled array, so without this bypass distance 3 is broken.

    // don't care about a0 anymore since we're physical
    always_comb begin
        rs1_v = (regf_we && (rs1_s == rd_s)) ? rd_v : data[rs1_s];
        rs2_v = (regf_we && (rs2_s == rd_s)) ? rd_v : data[rs2_s];
        mrs1_v = (regf_we && (mrs1_s == rd_s)) ? rd_v : data[mrs1_s];
        mrs2_v = (regf_we && (mrs2_s == rd_s)) ? rd_v : data[mrs2_s];
        mul_rs1_v = (regf_we && (mul_rs1_s == rd_s)) ? rd_v : data[mul_rs1_s];
        mul_rs2_v = (regf_we && (mul_rs2_s == rd_s)) ? rd_v : data[mul_rs2_s];
    end

endmodule