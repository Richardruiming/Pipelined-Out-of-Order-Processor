module memory_operation
    import rv32i_types::*;
(
    input  logic        clk,
    input  logic        rst,
    input  logic        flush,
    input  logic        in_valid,  
    input  instr_pkg    in_pkg,     
    input  logic        grant,      
    output logic        busy,       // an operation is waiting for writeback (blocks the memory RS from issuing)
    output instr_pkg    mem_pkg
);

    logic [31:0] addr;
    logic [1:0]  off;
    instr_pkg    next_pkg;

    assign addr = in_pkg.rs1_v + in_pkg.b; // b holds i_imm (load) or s_imm (store)
    assign off  = addr[1:0];
    assign busy = mem_pkg.valid;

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


    always_ff @(posedge clk) begin
        if (rst || flush) begin
            mem_pkg <= '0;
        end else if (!mem_pkg.valid || grant) begin
            mem_pkg <= next_pkg;
        end
    end

endmodule
