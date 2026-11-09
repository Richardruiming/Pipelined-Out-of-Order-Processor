module multiplier 
import rv32i_types::*;
(
    input logic clk,
    input logic rst,

    input logic         start,
    input logic [31:0]  a,
    input logic [31:0]  b,

    output logic        complete,
    output logic [63:0] product
);

    // designware mutiplier 
    DW_mult_seq #(
        .a_width     (32),
        .b_width     (32),
        .tc_mode     (0),
        .num_cyc     (8),
        .rst_mode    (0),
        .input_mode  (1),
        .output_mode (1),
        .early_start (0)
    ) multiplier (
        .clk      (clk),
        .rst_n    (~rst),
        .hold     (1'b0),
        .start    (start),
        .a        (a),
        .b        (b),
        .complete (complete),
        .product  (product)
    );

endmodule 