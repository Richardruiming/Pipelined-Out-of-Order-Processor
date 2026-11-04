module physical_regfile
(
    input   logic           clk,
    input   logic           rst,
    input   logic           regf_we,
    input   logic   [31:0]  rd_v,
    input   logic   [5:0]   rs1_s, rs2_s, rd_s,
    output  logic   [31:0]  rs1_v, rs2_v
);

    // this is essentially a basic reg file that has 64 entries

            logic   [31:0]  data [64];

    always_ff @(posedge clk) begin
        if (rst) begin
            for (integer i = 0; i < 64; i++) begin
                data[i] <= '0;
            end
        end else if (regf_we) begin // don't care about writing to a0 anymore
            data[rd_s] <= rd_v;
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
    end

endmodule : regfile