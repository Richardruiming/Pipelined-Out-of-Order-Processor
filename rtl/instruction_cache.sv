module instruction_cache (
    input   logic           clk,
    input   logic           rst,

    // cpu side signals, ufp -> upward facing port
    input   logic   [31:0]  ufp_addr,
    input   logic   [3:0]   ufp_rmask,
    input   logic   [3:0]   ufp_wmask,
    output  logic   [255:0] ufp_rdata,
    input   logic   [31:0]  ufp_wdata,
    output  logic           ufp_resp,

    // memory side signals, dfp -> downward facing port
    output  logic   [31:0]  dfp_addr,
    output  logic           dfp_read,
    output  logic           dfp_write,
    input   logic   [255:0] dfp_rdata,
    output  logic   [255:0] dfp_wdata,
    input   logic           dfp_resp
);
    typedef enum logic [2:0] {
        IDLE      = 3'b000,
        HIT       = 3'b001,
        WRITEBACK = 3'b010,
        ALLOCATE  = 3'b011,
        ALLOCATE_FINAL  = 3'b100
    } state_e;

    logic [2:0]     offset;
    logic [3:0]     index;
    logic [22:0]    tag;
    state_e state;
    state_e state_next;
    logic [3:0]     way_we; // that means we had a cache miss, we need to write to the victim way
    logic           lru_we; // whether we need to update lru, happens at every hit
    logic [255:0]   data_dout   [4];
    logic [22:0]    tag_dout    [4]; // tag driven by the cache in 4-way
    logic           valid_dout  [4];
    logic           dirty_dout  [4];
    logic [31:0]    data_wmask;     // enables into the 32-byte line
    logic [2:0]     lru_dout;
    logic [2:0]     lru_next;
    logic [3:0]     hit;
    logic           any_hit;
    logic [1:0]     hit_way;
    logic [1:0]     victim_way;
    logic           dfp_read_one_cycle;

    assign offset   = ufp_addr[4:2];
    assign index    = ufp_addr[8:5];
    assign tag      = ufp_addr[31:9];

    /////////////////////////////////////

    // so basically if I use the raw address to feed into index, tag, and offset, then use them to 
    // detect hit, the critical path is too long. So I use these registers to store the address
    // duringt the first cycle, request will appear on ufp_addr. Then in the next cycle,
    // use the registered address to detect hit.

    // cycle 1: ufp_addr -> req_tag, req_index, req_offset, req_wmask, req_wdata
    // cycle 2: use the latched data to compare and detect hit
    logic [22:0]    req_tag;
    logic [3:0]     req_index;
    logic [2:0]     req_offset;
    logic [3:0]     req_wmask;
    logic [31:0]    req_wdata;
    logic           req_write;
    always_ff @(posedge clk) begin
        if (state == IDLE) begin
            req_tag     <= tag;
            req_index   <= index;
            req_offset  <= offset;
            req_wmask   <= ufp_wmask;
            req_wdata   <= ufp_wdata;
        end
    end
    /////////////////////////////////////////

    assign hit[0] = valid_dout[0] && (tag_dout[0] == req_tag);
    assign hit[1] = valid_dout[1] && (tag_dout[1] == req_tag);
    assign hit[2] = valid_dout[2] && (tag_dout[2] == req_tag);
    assign hit[3] = valid_dout[3] && (tag_dout[3] == req_tag);

    assign req_write  = |req_wmask;
    assign data_wmask = {28'b0, req_wmask} << {req_offset, 2'b00}; // turns “which bytes of the 32-bit word to write” 
                                                                   // into “which bytes of the 32-byte line to write"

    always_comb begin
        any_hit = |hit;
        hit_way = {hit[2] | hit[3], hit[1] | hit[3]};
    end

    // tree PLRU: 
    // [0] is the root, [1] is between way 0 and 1; [2] is between 2 and 3
    always_comb begin
        if (lru_dout[0] == 1'b1) begin // right branch of the tree
            victim_way = {1'b1, lru_dout[2]};
        end else begin // left branch of the tree
            victim_way = {1'b0, lru_dout[1]};
        end
        lru_next = lru_dout;
        lru_next[0] = ~hit_way[1]; // flip left or right branch from the root
        if (hit_way[1]) lru_next[2] = ~hit_way[0]; // flip the right branch
        else            lru_next[1] = ~hit_way[0]; // flip the left branch
    end

    always_ff @( posedge clk ) begin
        if (rst) begin
            state <= IDLE;
        end else begin
            state <= state_next;
        end
    end

    always_comb begin
        state_next  = state;
        way_we      = '0;
        lru_we      = 1'b0;
        ufp_rdata   = '0;
        ufp_resp    = 1'b0;
        dfp_addr    = '0;
        dfp_read    = 1'b0;
        dfp_write   = 1'b0;
        dfp_wdata   = '0;
        unique case (state)
            IDLE: begin
                if ((|ufp_rmask) || (|ufp_wmask)) begin
                    $display("[ICACHE] IDLE and HIT");
                    state_next  = HIT;
                end
            end
            HIT: begin
                if (any_hit) begin
                    ufp_resp    = 1'b1;
                    ufp_rdata   = data_dout[hit_way]; // for instructions, output entire cacheline
                    lru_we      = 1'b1;
                    if (req_write) begin
                        way_we[hit_way] = 1'b1; // write only the selected bytes, mark dirty
                    end
                    state_next  = IDLE;
                end else if (dirty_dout[victim_way]) begin
                    state_next  = WRITEBACK;
                end else begin
                    $display("[ICACHE] HIT AND ALLOCATE");
                    state_next  = ALLOCATE;
                end
            end
            WRITEBACK: begin
                dfp_write   = 1'b1;
                dfp_addr    = {tag_dout[victim_way], req_index, 5'b0};
                dfp_wdata   = data_dout[victim_way];
                if (dfp_resp) begin
                    state_next = ALLOCATE;
                end
            end
            ALLOCATE: begin
                $display("ALLOCATE REACHED, DFP READ IS ASSERTED");
                dfp_read    = 1'b1;
                dfp_addr    = {req_tag, req_index, 5'b0};
                state_next = ALLOCATE_FINAL;
            end

            ALLOCATE_FINAL: begin
                dfp_read = 1'b0;
                if (dfp_resp) begin
                    way_we[victim_way]  = 1'b1;
                    state_next = IDLE;
                end
            end
            default: begin
                state_next  = IDLE;
            end
        endcase
    end

    always_ff @( posedge clk ) begin 
        if (dfp_read) begin
            dfp_read_one_cycle <= 1'b1;
        end
        if (dfp_read && dfp_read_one_cycle) begin
            dfp_read_one_cycle <= '0;
        end
    end

    // csb0: chip select, active low. 1 means SRAM does nothing this cycle
    // web0: write enable, active low. 1 means SRAM does nothing this cycle
    generate for (genvar i = 0; i < 4; i++) begin : arrays
        mp_cache_data_array data_array (
            .clk0       (clk),
            //.csb0       (~(state != IDLE | way_we[i])), 
            .csb0 (~((state != IDLE) || (|ufp_rmask) || (|ufp_wmask) || way_we[i])),
            .web0       (~way_we[i]),

            // when in ALLOCATE_FINAL that means all 256 bits are being written, data comes from dram
            // else it comes from the cpu, then we use wmask
            .wmask0     ((state == ALLOCATE_FINAL) ? '1 : data_wmask),
            //.addr0      (index),
            .addr0 ((state == IDLE) ? index : req_index),
            ///////// ///////////
            .din0       ((state == ALLOCATE_FINAL) ? dfp_rdata : {8{req_wdata}}), // copy it 8 times and wmask select
            .dout0      (data_dout[i])
        );
        mp_cache_tag_array tag_array (
            .clk0       (clk),
           // .csb0       (~(state != IDLE | way_we[i])),
            .csb0 (~((state != IDLE) || (|ufp_rmask) || (|ufp_wmask) || way_we[i])),
//////////////////////////
            .web0       (~way_we[i]),
            //.addr0      (index),
            .addr0 ((state == IDLE) ? index : req_index),
            ///////////////////////////
            .din0       (req_tag),
            .dout0      (tag_dout[i])   
        );
        sp_ff_array dirty_array (
            .clk0       (clk),
            .rst0       (rst),
            ////////////////////
           // .csb0       (~(state != IDLE | way_we[i])),
            .csb0 (~((state != IDLE) || (|ufp_rmask) || (|ufp_wmask) || way_we[i])),
            .web0       (~way_we[i]),
            //.addr0      (index),
            .addr0 ((state == IDLE) ? index : req_index),
            ///////////////
            .din0       (state == HIT), // write hit dirties the line, fill leaves it clean
            .dout0      (dirty_dout[i])
        );
        sp_ff_array valid_array (
            .clk0       (clk),
            .rst0       (rst),
            ////////////////////
           // .csb0       (~(state != IDLE | way_we[i])),
            .csb0 (~((state != IDLE) || (|ufp_rmask) || (|ufp_wmask) || way_we[i])),
            .web0       (~way_we[i]),
            //.addr0      (index),
            .addr0 ((state == IDLE) ? index : req_index),
            //////////////////////
            .din0       (1'b1),
            .dout0      (valid_dout[i])
        );
    end endgenerate

    sp_ff_array #(
        .WIDTH      (3)
    ) lru_array (
        .clk0       (clk),
        .rst0       (rst),
        ////////////////
        //.csb0       (~(state != IDLE | lru_we)),
        .csb0 (~((state != IDLE) || (|ufp_rmask) || (|ufp_wmask) || lru_we)),
        ///////////////
        .web0       (~lru_we),

        ////////////
        //.addr0      (index),
        .addr0 ((state == IDLE) ? index : req_index),
        ////////////

        .din0       (lru_next),
        .dout0      (lru_dout)
    );

endmodule