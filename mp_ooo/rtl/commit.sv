module commit 
import rv32i_types::*;
(
    input logic        rst,
    input logic        flush,

    input logic        rob_empty,
    input rob_entry    rob_dout,
    output logic       rob_pop,

    output logic       rrat_we,
    output logic [4:0] rrat_rd_addr,
    output logic [5:0] rrat_rd_paddr,

    input logic  [5:0] old_preg,

    output logic       write_free,
    output logic [5:0] write_reg
);

always_comb begin
    rob_pop = 1'b0; // defaults
    rrat_we = 1'b0;
    rrat_rd_addr = '0;
    rrat_rd_paddr = '0;
    write_free = 1'b0;
    write_reg = '0;

    if(!rst && !flush && !rob_empty && rob_dout.valid && rob_dout.complete) begin // pop if rob head is valid and complete
        rob_pop = 1'b1;

        if(rob_dout.regf_we && rob_dout.rd_addr != 5'd0) begin // wb to rrat if we write to rd
            rrat_we = 1'b1;
            rrat_rd_addr = rob_dout.rd_addr; // write our new committed reg to the rrat 
            rrat_rd_paddr = rob_dout.rd_paddr;

            write_free = 1'b1; // write to free list the old value in rrat (aka the old committed reg overwritten by our new commit)
            write_reg = old_preg;
        end
    end
end

endmodule 