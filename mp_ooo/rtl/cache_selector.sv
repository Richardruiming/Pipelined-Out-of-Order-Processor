module cache_selector 
import rv32i_types::*;
(   
    input logic clk,
    input logic rst,

    input logic [31:0]   ic_addr,
    input logic          ic_read,
    output logic [255:0] ic_rdata,
    output logic         ic_resp,
  
    input logic [31:0]   dc_addr,
    input logic          dc_read,
    input logic          dc_write,
    input logic [255:0]  dc_wdata,
    output logic [255:0] dc_rdata,
    output logic         dc_resp,

    output logic [31:0]  arb_addr,
    output logic         arb_read,
    output logic         arb_write,
    output logic [255:0] arb_wdata,
    input logic [255:0]  arb_rdata,
    input logic          arb_resp,
    input logic          arb_ready
);

    // becuase we only have 1 DRAM, this module is essentially an advanced mux
    // it chooses which request will be sent to and from DRAM 

    logic busy;
    logic owner; // 0 - icache, 1 - dcache 

    logic grant_ic, grant_dc;

    always_comb begin
        grant_ic = 1'b0;
        grant_dc = 1'b0;
        arb_addr = '0;
        arb_read = 1'b0;
        arb_write = 1'b0;
        arb_wdata = '0;

        if(!busy && arb_ready) begin
            if(dc_read || dc_write) begin // give adaptor dc data if dcache active
                grant_dc = 1'b1;
                arb_addr = dc_addr;
                arb_read = dc_read;
                arb_write = dc_write;
                arb_wdata = dc_wdata;
            end
            else if(ic_read) begin // if dache inactive and icache is, give adaptor icache data
                grant_ic = 1'b1;
                arb_addr = ic_addr;
                arb_read = ic_read;
            end
        end
    end

    always_ff @(posedge clk) begin
        if(rst) begin
            busy <= 1'b0;
            owner <= 1'b0; // default to icache
        end
        else begin
            if(!busy && (grant_ic || grant_dc)) begin // set busy if granted mem req, set owner 
                busy <= 1'b1;
                owner <= grant_dc;
            end
            else if(busy && arb_resp) begin // not busy if response from adaptor
                busy <= 1'b0;
            end
        end
    end

    // assign outputs 
    assign ic_rdata = arb_rdata;
    assign dc_rdata = arb_rdata;
    assign ic_resp = busy && !owner && arb_resp;
    assign dc_resp = busy &&  owner && arb_resp;

endmodule