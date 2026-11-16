module rob 
import rv32i_types::*;
(
    input  logic clk,
    input  logic rst,
    input  logic flush,
    input  logic push,
    input  rob_entry din,
    output logic full,
    input  logic pop,
    output rob_entry dout,
    output logic empty,

    output logic [3:0] tail_idx,
    input  logic       wb,
    input  logic [3:0] wb_rob_idx,
    input  rob_entry   wb_din // result fields (RVFI info) written at writeback

);
   
    rob_entry mem [0:15]; // 16 ROB entries
    logic [3:0] write_ptr, read_ptr;
    logic [4:0] curr_count; // one extra bit so it can represent QUEUE_DEPTH (full)
    logic do_push, do_pop;

    assign empty = (curr_count == 0);
    assign full = (curr_count == 5'd16);
    assign do_pop = pop && !empty && mem[read_ptr].complete && mem[read_ptr].valid; // pop valid & complete insts
    assign do_push = push && (!full || do_pop);
    assign dout = empty ? '0 : mem[read_ptr];

    assign tail_idx = write_ptr;

    always_ff @(posedge clk) begin
        if (rst || flush) begin
            write_ptr <= '0;
            read_ptr <= '0;
            curr_count <= '0;
            
            for(logic [4:0] i = 5'd0; i < 5'd16; i += 5'd1) begin
                mem[i].valid <= 1'b0;
            end

        end else begin
            if (do_push) begin
                mem[write_ptr] <= din; // when we push in inst, mark valid but not complete
                mem[write_ptr].valid <= 1'b1;
                mem[write_ptr].complete <= 1'b0;

                write_ptr <= write_ptr + 1'b1; // this should wrap around by itself due to overflow
            end
            if (do_pop) begin
                if(!(do_push && (read_ptr == write_ptr))) begin // only invalidate free space if not pushing to it
                    mem[read_ptr].valid <= 1'b0;
                end
                read_ptr <= read_ptr + 1'b1;
            end
            case ({do_push, do_pop})
                2'b10: begin 
                    curr_count <= curr_count + 1'b1;
                end 
                2'b01: begin 
                    curr_count <= curr_count - 1'b1;
                end
                default: curr_count <= curr_count; // if both push and pop, or no-push-no-pop, count doesn't change
            endcase
            if(wb && mem[wb_rob_idx].valid && !(do_push && wb_rob_idx == write_ptr) && !(do_pop && wb_rob_idx == read_ptr)) begin // wb only if not modifying spot
                mem[wb_rob_idx].complete <= 1'b1;
                mem[wb_rob_idx].rs1_v <= wb_din.rs1_v;
                mem[wb_rob_idx].rs2_v <= wb_din.rs2_v;
                mem[wb_rob_idx].rd_wdata <= wb_din.rd_wdata;
                mem[wb_rob_idx].pc_wdata <= wb_din.pc_wdata;
                mem[wb_rob_idx].mem_addr <= wb_din.mem_addr;
                mem[wb_rob_idx].mem_rmask <= wb_din.mem_rmask;
                mem[wb_rob_idx].mem_wmask <= wb_din.mem_wmask;
                mem[wb_rob_idx].mem_rdata <= wb_din.mem_rdata;
                mem[wb_rob_idx].mem_wdata <= wb_din.mem_wdata;
                mem[wb_rob_idx].branch_taken  <= wb_din.branch_taken;
                mem[wb_rob_idx].branch_target <= wb_din.branch_target;
                mem[wb_rob_idx].branch_order  <= wb_din.branch_order;
            end
        end
    end
endmodule