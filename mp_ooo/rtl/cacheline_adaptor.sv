module cacheline_adaptor (
    input   logic               clk,
    input   logic               rst,

    input logic [31:0]          adaptor_addr,
    input logic                 adaptor_read,
    input logic                 adaptor_write,
    output logic [255:0]        adaptor_rdata,
    input logic [255:0]         adaptor_wdata,
    output logic                adaptor_resp,
    output logic                adaptor_ready,

    output  logic [31:0]        dram_addr,
    output  logic               dram_read,
    output  logic               dram_write,
    output  logic [63:0]        dram_wdata,


    input   logic               dram_ready,
    input   logic [63:0]        dram_rdata,
    input   logic               dram_rvalid
);  


    typedef enum logic [2:0] { // states for reading and writing 
        IDLE,
        READ_REQ,
        READ_DATA,
        WRITE_DATA,
        DONE
    } state_t;

    state_t state, state_next;

    logic [31:0] addr_reg;
    logic [255:0] write_buffer;
    logic [1:0] beat_count;

    always_comb begin 
        state_next   = state; 
        adaptor_resp = 1'b0; 
        adaptor_ready = 1'b0;

        dram_addr = addr_reg;
        dram_read = 1'b0;
        dram_write = 1'b0;
        dram_wdata = '0;

        unique case (state) 
            IDLE: begin // send to either read OR write 
                adaptor_ready = 1'b1;
                if (adaptor_read) begin 
                    state_next = READ_REQ; 
                end else if(adaptor_write) begin 
                    state_next = WRITE_DATA; 
                end
            end 

            READ_REQ: begin // send the read request if dram is ready 
                dram_read = 1'b1;
                if(dram_ready) begin
                    state_next = READ_DATA;
                end
            end

            READ_DATA: begin
                if(dram_rvalid && beat_count == 2'd3) begin // go to done once we get 4 bursts 
                    state_next = DONE;
                end
            end

            WRITE_DATA: begin
                dram_write = 1'b1;
                dram_wdata = write_buffer[64*beat_count +: 64]; // set write data

                if(dram_ready && beat_count == 2'd3) begin // done after 4 valid writes
                    state_next = DONE;
                end
            end

            DONE: begin
                adaptor_resp = 1'b1;
                state_next = IDLE;
            end
            default: state_next = IDLE;
        endcase 
    end


    always_ff @( posedge clk ) begin
        if (rst) begin
            state <= IDLE;
            addr_reg <= '0;
            write_buffer <= '0;
            adaptor_rdata <= '0;
            beat_count <= '0;
        end else begin
            state <= state_next;
            case (state)

                IDLE: begin  
                    if(adaptor_read || adaptor_write) begin // latch inputs upon request
                        addr_reg <= adaptor_addr;
                        write_buffer <= adaptor_wdata;
                        beat_count <= '0;
                    end
                end

                READ_DATA: begin // if we get valid read data, latch it and increase beat count
                    if(dram_rvalid) begin
                        adaptor_rdata[64*beat_count +: 64] <= dram_rdata;
                        beat_count <= beat_count + 2'd1;
                    end
                end

                WRITE_DATA: begin
                    if(dram_ready) begin // increase beat count on each write
                        beat_count <= beat_count + 2'd1;
                    end
                end

                default: begin
                end

            endcase 
        end
    end

endmodule