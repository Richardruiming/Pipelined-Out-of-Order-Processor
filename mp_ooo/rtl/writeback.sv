module writeback
import rv32i_types::*;
(
    input  instr_pkg    execute_pkg,

    output logic        prf_we,
    output logic [5:0]  prd_s,
    output logic [31:0] prd_v,

    output logic        broadcast_valid,
    output logic [5:0]  broadcast_reg,

    output logic        rob_wb,
    output logic [3:0]  rob_wb_idx
);

// prf writebacks
assign prf_we = execute_pkg.valid && execute_pkg.regf_we && (execute_pkg.rd_s != 5'd0); // writeback if valid and wb
assign prd_s  = execute_pkg.prd;
assign prd_v  = execute_pkg.aluout;

// broadcast to reservation station
assign broadcast_valid = prf_we;
assign broadcast_reg   = execute_pkg.prd;

// signal to rob and mark as completed 
assign rob_wb     = execute_pkg.valid; // not we, just valid 
assign rob_wb_idx = execute_pkg.rob_idx;

endmodule 