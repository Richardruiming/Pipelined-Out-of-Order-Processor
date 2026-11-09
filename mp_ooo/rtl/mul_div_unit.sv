module mul_div_unit
import rv32i_types::*;
(   
    input logic clk,
    input logic rst,
    input logic flush,

    input logic      in_valid,
    input instr_pkg  in_pkg,
    input logic      grant,
    
    output logic     busy,
    output instr_pkg result_pkg
);

mul_div_state_t state;

instr_pkg saved_pkg;
logic [31:0] saved_result;

logic mul_start, div_start;
logic mul_complete, div_complete;

logic [63:0] product;
logic [31:0] quotient, remainder;
logic        divide_by_zero;

logic a_neg, b_neg;
logic saved_a_neg, saved_b_neg;

logic [31:0] a_mag, b_mag;
logic [63:0] corrected_product;
logic [31:0] corrected_quotient;
logic [31:0] corrected_remainder;

always_comb begin
    a_neg = 1'b0;
    b_neg = 1'b0;

    if(in_pkg.is_mul) begin // check if operands are negative
        a_neg = ((in_pkg.funct3 == 3'b001) || (in_pkg.funct3 == 3'b010)) && in_pkg.rs1_v[31]; // mulh & mulhsu
        b_neg = (in_pkg.funct3 == 3'b001) && in_pkg.rs2_v[31]; // mulh
    end
    else if (in_pkg.is_div) begin
        a_neg = !in_pkg.funct3[0] && in_pkg.rs1_v[31]; // div and rem
        b_neg = !in_pkg.funct3[0] && in_pkg.rs2_v[31];
    end
end

// pass in unsigned vals into mul/div, even if they are signed, we correct later
assign a_mag = a_neg ? -in_pkg.rs1_v : in_pkg.rs1_v; 
assign b_mag = b_neg ? -in_pkg.rs2_v : in_pkg.rs2_v;

// start mul/div when we get valid inputs and we aren't currrently operating
assign mul_start = !rst && !flush && (state == IDLE) && in_valid && in_pkg.valid && in_pkg.is_mul;
assign div_start = !rst && !flush && (state == IDLE) && in_valid && in_pkg.valid && in_pkg.is_div;

multiplier mul (
    .clk(clk),
    .rst(rst || flush),
    .start(mul_start),
    .a(a_mag),
    .b(b_mag),
    .complete(mul_complete),
    .product(product)
);

divider div (
    .clk(clk),
    .rst(rst || flush),
    .start(div_start),
    .a(a_mag),
    .b(b_mag),
    .complete(div_complete),
    .quotient(quotient),
    .remainder(remainder),
    .divide_by_zero(divide_by_zero)
);

// re-sign result 
assign corrected_product = (saved_a_neg ^ saved_b_neg) ? -product : product;
assign corrected_quotient = (saved_a_neg ^ saved_b_neg) ? -quotient : quotient;
assign corrected_remainder = saved_a_neg ? -remainder : remainder;

// assign the output 
always_comb begin
    busy = (state != IDLE);
    result_pkg = saved_pkg;
    result_pkg.aluout = saved_result;
    result_pkg.pc_wdata = saved_pkg.pc + 32'd4;
    result_pkg.valid = (state == RESULT);
end

always_ff @(posedge clk) begin
    if(rst || flush) begin
        state <= IDLE;
        saved_pkg <= '0;
        saved_result <= '0;
        saved_a_neg <= 1'b0;
        saved_b_neg <= 1'b0;
    end
    else begin
        case(state)
            IDLE: begin
                if(mul_start || div_start) begin // save package
                    saved_pkg <= in_pkg;
                    saved_a_neg <= a_neg;
                    saved_b_neg <= b_neg;
                    state <= RUNNING;
                end
            end

            RUNNING: begin
                if(saved_pkg.is_mul && mul_complete) begin
                    case(saved_pkg.funct3)
                        3'b000: saved_result <= corrected_product[31:0];
                        default: saved_result <= corrected_product[63:32];
                    endcase

                    state <= RESULT;
                end
                else if(saved_pkg.is_div && div_complete) begin
                    if(saved_pkg.rs2_v == 32'd0) begin // div by 0 case
                        if(saved_pkg.funct3[1])
                            saved_result <= saved_pkg.rs1_v;
                        else
                            saved_result <= 32'hffffffff;
                    end
                    else if(!saved_pkg.funct3[0] && saved_pkg.rs1_v == 32'h80000000 && saved_pkg.rs2_v == 32'hffffffff) begin // int_min / -1 overflow 
                        if(saved_pkg.funct3[1])
                            saved_result <= 32'd0;
                        else 
                            saved_result <= 32'h80000000;
                    end 
                    else begin // regular case
                        if(saved_pkg.funct3[1])
                            saved_result <= corrected_remainder;
                        else
                            saved_result <= corrected_quotient;
                    end

                    state <= RESULT;
                end
            end

            RESULT: begin
                if(grant)
                    state <= IDLE;
            end

            default: state <= IDLE;
        endcase
    end
end

endmodule