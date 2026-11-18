module load_store_unit
import rv32i_types::*;
(
    input  logic        clk,
    input  logic        rst,
    input  logic        rob_empty,
    input  rob_entry    rob_dout,
    output logic [31:0] dc_addr,

    input  logic [3:0]  dc_rmask,
    input  logic [31:0]  dc_rdata,

    output logic [3:0]  dc_wmask,
    output logic [31:0] dc_wdata,

    input  logic        dc_resp,
    output logic        store_done
);

    typedef enum logic [1:0] {
        IDLE = 2'b00,
        SECOND  = 2'b01,
        THIRD = 2'b10
    } store_state;

    store_state state;
    logic head_is_store;
    // we perform store at commit
    assign head_is_store = !rob_empty && rob_dout.valid && rob_dout.complete && (|rob_dout.mem_wmask);

    always_ff @(posedge clk) begin
        if (rst) state <= IDLE;
        else begin
            unique case (state)
                IDLE:  if (head_is_store) state <= SECOND;
                SECOND:   state <= THIRD;
                THIRD:  if (dc_resp) state <= IDLE;
                default: state <= IDLE;
            endcase
        end
    end

    always_comb begin
        dc_addr    = '0;
        dc_wmask   = '0;
        dc_wdata   = '0;
        store_done = 1'b0;
        if (state != IDLE) begin
            dc_addr  = rob_dout.mem_addr;
            dc_wmask = rob_dout.mem_wmask;
            dc_wdata = rob_dout.mem_wdata;
        end
        if (state == THIRD && dc_resp) store_done = 1'b1;
    end

endmodule : load_store_unit
