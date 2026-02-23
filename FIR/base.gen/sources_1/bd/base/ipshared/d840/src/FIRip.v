`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: FIT CVUT
// Engineer: Matko Marjanac, Niko Sikic
// 
// Design Name: 
// Module Name: direct_filter
// Project Name: Custom FIR filter
// Target Devices: Pynq Z2
// Tool Versions: AMD Vivado Design Suite 2025.1
// 
// 
// 
//////////////////////////////////////////////////////////////////////////////////


module FIRip #
(
    parameter ADDR_WIDTH = 12,
    parameter C_AXIS_TDATA_WIDTH = 32,
    parameter integer N_TAPS = 128,
    parameter integer N_DSP = 16,
    parameter integer N_LAYERS = 8,
    parameter integer COEFF_ADDR_WIDTH = 16,
    parameter integer INPUT_WIDTH = 24,
    parameter integer COEFF_WIDTH = 16,
    parameter integer OUTPUT_WIDTH = 24,
    parameter integer MAC_WIDTH = COEFF_WIDTH + INPUT_WIDTH,
    parameter integer ACC_WIDTH = MAC_WIDTH + 8,
    localparam integer DSP_W = $clog2(N_DSP),
    localparam integer LAYER_W = $clog2(N_LAYERS)
)
(
    // AXI Stream slave (input)
    input  wire                               s00_axis_aclk,
    input  wire                               s00_axis_aresetn,
    input  wire [C_AXIS_TDATA_WIDTH-1:0]      s00_axis_tdata,
    input  wire [(C_AXIS_TDATA_WIDTH/8)-1:0]  s00_axis_tstrb,
    input  wire                               s00_axis_tvalid,
    output wire                               s00_axis_tready,
    input  wire                               s00_axis_tlast,

    // AXI Stream master (output)
    input  wire                               m00_axis_aclk,
    input  wire                               m00_axis_aresetn,
    output wire [C_AXIS_TDATA_WIDTH-1:0]      m00_axis_tdata,
    output wire [(C_AXIS_TDATA_WIDTH/8)-1:0]  m00_axis_tstrb,
    output wire                               m00_axis_tvalid,
    input  wire                               m00_axis_tready,
    output wire                               m00_axis_tlast,

    // BRAM Port Interface (coefficients)
    output wire                               coeff_bram_clk,
    output wire                               coeff_bram_en,
    output wire [COEFF_ADDR_WIDTH-1:0]        coeff_bram_addr,
    input  wire [31:0]                        coeff_bram_dout,
    
    // AXI GPIO RESET from PS
    input wire                                reset_filter
);
    
// =============================================================================
// RESET_FILTER SYNCHRONIZER
// =============================================================================
reg reset_filter_sync1 = 1'b0;
reg reset_filter_sync2 = 1'b0;
reg reset_filter_sync3 = 1'b0;
wire reset_filter_pulse;

assign reset_filter_pulse = reset_filter_sync2 & ~reset_filter_sync3;

always @(posedge m00_axis_aclk) begin
    if (~m00_axis_aresetn) begin
        reset_filter_sync1 <= 1'b0;
        reset_filter_sync2 <= 1'b0;
        reset_filter_sync3 <= 1'b0;
    end else begin
        reset_filter_sync1 <= reset_filter;
        reset_filter_sync2 <= reset_filter_sync1;
        reset_filter_sync3 <= reset_filter_sync2;
    end
end

// =============================================================================
// ASYNC FIFO
// =============================================================================
localparam MEM_WIDTH = C_AXIS_TDATA_WIDTH + 1;

reg [ADDR_WIDTH:0] wr_ptr_reg = {ADDR_WIDTH+1{1'b0}}, wr_ptr_next;
reg [ADDR_WIDTH:0] wr_ptr_gray_reg = {ADDR_WIDTH+1{1'b0}}, wr_ptr_gray_next;
reg [ADDR_WIDTH:0] wr_addr_reg = {ADDR_WIDTH+1{1'b0}};
reg [ADDR_WIDTH:0] rd_ptr_reg = {ADDR_WIDTH+1{1'b0}}, rd_ptr_next;
reg [ADDR_WIDTH:0] rd_ptr_gray_reg = {ADDR_WIDTH+1{1'b0}}, rd_ptr_gray_next;
reg [ADDR_WIDTH:0] rd_addr_reg = {ADDR_WIDTH+1{1'b0}};

reg [ADDR_WIDTH:0] wr_ptr_gray_sync1_reg = {ADDR_WIDTH+1{1'b0}};
reg [ADDR_WIDTH:0] wr_ptr_gray_sync2_reg = {ADDR_WIDTH+1{1'b0}};
reg [ADDR_WIDTH:0] rd_ptr_gray_sync1_reg = {ADDR_WIDTH+1{1'b0}};
reg [ADDR_WIDTH:0] rd_ptr_gray_sync2_reg = {ADDR_WIDTH+1{1'b0}};

reg s00_rst_sync1_reg = 1'b1;
reg s00_rst_sync2_reg = 1'b1;
reg s00_rst_sync3_reg = 1'b1;
reg m00_rst_sync1_reg = 1'b1;
reg m00_rst_sync2_reg = 1'b1;
reg m00_rst_sync3_reg = 1'b1;

reg [MEM_WIDTH-1:0] mem[(2**ADDR_WIDTH)-1:0];
reg [MEM_WIDTH-1:0] mem_read_data_reg = {MEM_WIDTH{1'b0}};
reg mem_read_data_valid_reg = 1'b0, mem_read_data_valid_next;
wire [MEM_WIDTH-1:0] mem_write_data;

wire full;
wire empty;
reg write;
reg read;

assign mem_write_data = {s00_axis_tlast, s00_axis_tdata};

assign full = ((wr_ptr_gray_reg[ADDR_WIDTH] != rd_ptr_gray_sync2_reg[ADDR_WIDTH]) &&
               (wr_ptr_gray_reg[ADDR_WIDTH-1] != rd_ptr_gray_sync2_reg[ADDR_WIDTH-1]) &&
               (wr_ptr_gray_reg[ADDR_WIDTH-2:0] == rd_ptr_gray_sync2_reg[ADDR_WIDTH-2:0]));

assign empty = rd_ptr_gray_reg == wr_ptr_gray_sync2_reg;

assign s00_axis_tready = ~full & ~s00_rst_sync3_reg;

// Reset sync (s00 domain)
always @(posedge s00_axis_aclk) begin
    if (!s00_axis_aresetn) begin
        s00_rst_sync1_reg <= 1'b1;
        s00_rst_sync2_reg <= 1'b1;
        s00_rst_sync3_reg <= 1'b1;
    end else begin
        s00_rst_sync1_reg <= 1'b0;
        s00_rst_sync2_reg <= s00_rst_sync1_reg | m00_rst_sync1_reg | reset_filter;
        s00_rst_sync3_reg <= s00_rst_sync2_reg;
    end
end

// Reset sync (m00 domain)
always @(posedge m00_axis_aclk) begin
    if (!m00_axis_aresetn) begin
        m00_rst_sync1_reg <= 1'b1;
        m00_rst_sync2_reg <= 1'b1;
        m00_rst_sync3_reg <= 1'b1;
    end else begin
        m00_rst_sync1_reg <= 1'b0;
        m00_rst_sync2_reg <= s00_rst_sync1_reg | m00_rst_sync1_reg | reset_filter;
        m00_rst_sync3_reg <= m00_rst_sync2_reg;
    end
end

// Write pointer (s00 domain)
always @* begin
    write = 1'b0;
    wr_ptr_next = wr_ptr_reg;
    wr_ptr_gray_next = wr_ptr_gray_reg;
    if (s00_axis_tvalid) begin
        if (~full) begin
            write = 1'b1;
            wr_ptr_next = wr_ptr_reg + 1;
            wr_ptr_gray_next = wr_ptr_next ^ (wr_ptr_next >> 1);
        end
    end
end

always @(posedge s00_axis_aclk) begin
    if (s00_rst_sync3_reg) begin
        wr_ptr_reg <= {ADDR_WIDTH+1{1'b0}};
        wr_ptr_gray_reg <= {ADDR_WIDTH+1{1'b0}};
    end else begin
        wr_ptr_reg <= wr_ptr_next;
        wr_ptr_gray_reg <= wr_ptr_gray_next;
    end
    wr_addr_reg <= wr_ptr_next;
    if (write) begin
        mem[wr_addr_reg[ADDR_WIDTH-1:0]] <= mem_write_data;
    end
end

// Pointer sync (s00 domain)
always @(posedge s00_axis_aclk) begin
    if (s00_rst_sync3_reg) begin
        rd_ptr_gray_sync1_reg <= {ADDR_WIDTH+1{1'b0}};
        rd_ptr_gray_sync2_reg <= {ADDR_WIDTH+1{1'b0}};
    end else begin
        rd_ptr_gray_sync1_reg <= rd_ptr_gray_reg;
        rd_ptr_gray_sync2_reg <= rd_ptr_gray_sync1_reg;
    end
end

// Pointer sync (m00 domain)
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        wr_ptr_gray_sync1_reg <= {ADDR_WIDTH+1{1'b0}};
        wr_ptr_gray_sync2_reg <= {ADDR_WIDTH+1{1'b0}};
    end else begin
        wr_ptr_gray_sync1_reg <= wr_ptr_gray_reg;
        wr_ptr_gray_sync2_reg <= wr_ptr_gray_sync1_reg;
    end
end

// =============================================================================
// COEFFICIENT LOADING - OPTIMIZED FOR DSP INFERENCE
// =============================================================================

reg [2:0] coeff_state = 3'b000;
localparam COEFF_IDLE    = 3'b000;
localparam COEFF_WAIT1   = 3'b001;
localparam COEFF_WAIT2   = 3'b010;
localparam COEFF_WAIT3   = 3'b011;
localparam COEFF_LOAD    = 3'b100;
localparam COEFF_DONE    = 3'b101;

(* direct_enable = "yes" *) wire coeffs_loaded;
assign coeffs_loaded = (coeff_state == COEFF_DONE);

// BRAM interface
reg [COEFF_ADDR_WIDTH-1:0] bram_addr = 0;
wire [31:0] bram_data;
assign bram_data = coeff_bram_dout;

assign coeff_bram_clk = m00_axis_aclk;
assign coeff_bram_en = 1;
assign coeff_bram_addr = bram_addr;

reg [COEFF_ADDR_WIDTH:0] write_index = 0;
reg [COEFF_ADDR_WIDTH:0] load_counter = 0;

// Register all read addresses
reg [$clog2(N_TAPS)-1:0] coeff_addr [0:N_DSP-1];
// Counters
reg [LAYER_W-1:0] layer_count;           
reg [DSP_W-1:0] sum_count;  
 
// Coefficients
wire signed [COEFF_WIDTH-1:0] coeff_mux [0:N_DSP-1];

// Control signals for coefficient BRAMs
wire [N_DSP-1:0] coeff_we;              // Write enable for each BRAM
wire [LAYER_W-1:0] coeff_wr_addr;       // Write address (which layer)
wire [LAYER_W-1:0] coeff_rd_addr;       // Read address (current layer)
wire signed [COEFF_WIDTH-1:0] coeff_wr_data;  // Data to write

// Assign common signals
assign coeff_wr_data = $signed(coeff_bram_dout[15:0]);
assign coeff_wr_addr = (load_counter - 1) / N_DSP;  // Which layer to write
assign coeff_rd_addr = layer_count;                  // Read current layer

// Generate write enables - only enable the BRAM that matches current DSP index
genvar dsp_idx;
generate
    for (dsp_idx = 0; dsp_idx < N_DSP; dsp_idx = dsp_idx + 1) begin : gen_we
        assign coeff_we[dsp_idx] = (coeff_state == COEFF_LOAD) && 
                                   (load_counter != 0) && 
                                   (((load_counter - 1) % N_DSP) == dsp_idx);
    end
endgenerate

// Instantiate N_DSP coefficient BRAMs
generate
    for (dsp_idx = 0; dsp_idx < N_DSP; dsp_idx = dsp_idx + 1) begin : gen_coeff_brams
        coeff_bram #(
            .DEPTH(N_LAYERS),
            .WIDTH(COEFF_WIDTH),
            .ADDR_WIDTH(LAYER_W)
        ) coeff_bram_inst (
            .clk(m00_axis_aclk),
            .we(coeff_we[dsp_idx]),
            .wr_addr(coeff_wr_addr),
            .rd_addr(coeff_rd_addr),
            .wr_data(coeff_wr_data),
            .rd_data(coeff_mux[dsp_idx])
        );
    end
endgenerate

// Coefficient loading state machine
integer k;
always @(posedge m00_axis_aclk) begin
    if (~m00_axis_aresetn) begin
        coeff_state <= COEFF_IDLE;
        load_counter <= 0;
        bram_addr <= 0;
        write_index <= 0;
        
    end else begin
        case (coeff_state)
            COEFF_IDLE: begin
                if (reset_filter_pulse) begin
                    coeff_state <= COEFF_WAIT1;
                    load_counter <= 0;
                    bram_addr <= 0;
                    write_index <= 0;
                end
            end

            COEFF_WAIT1: begin
                coeff_state <= COEFF_WAIT2;
            end
    
            COEFF_WAIT2: begin
                coeff_state <= COEFF_WAIT3;
            end
    
            COEFF_WAIT3: begin
                coeff_state <= COEFF_LOAD;
            end
            
            COEFF_LOAD: begin
                if (load_counter < N_TAPS) begin
                    bram_addr <= 4 * load_counter;
                end 
                
                load_counter <= load_counter + 1;
                
                if (load_counter == N_TAPS) begin
                    coeff_state <= COEFF_DONE;
                end else begin
                    coeff_state <= COEFF_WAIT1;
                end
            end
            
            COEFF_DONE: begin
                if (reset_filter_pulse) begin
                    coeff_state <= COEFF_WAIT1;
                    load_counter <= 0;
                    bram_addr <= 0;
                    write_index <= 0;
                end
            end
            
            default: coeff_state <= COEFF_IDLE;
        endcase
    end
end

// Extracted from FIFO
wire signed [INPUT_WIDTH-1:0] fifo_sample;
wire fifo_tlast;
assign fifo_sample = $signed(mem_read_data_reg[INPUT_WIDTH-1:0]);
assign fifo_tlast = mem_read_data_reg[C_AXIS_TDATA_WIDTH];

// Output registers
reg [C_AXIS_TDATA_WIDTH-1:0] m00_data_reg = 0;
reg m00_tlast_reg = 1'b0;
reg m00_axis_tvalid_reg = 1'b0;
reg m00_axis_tvalid_next;

// Output assignments
assign m00_axis_tstrb = {(C_AXIS_TDATA_WIDTH/8){1'b1}};
assign m00_axis_tvalid = m00_axis_tvalid_reg;
assign m00_axis_tlast = m00_tlast_reg;
assign m00_axis_tdata = m00_data_reg;

// =============================================================================
// TIME-MULTIPLEXED FIR FILTER WITH PIPELINED ACCUMULATION
// =============================================================================

// State machine states 
reg [2:0] fir_state;
localparam FIR_IDLE       = 3'b000;
localparam FIR_WAIT1      = 3'b001;
localparam FIR_MAC        = 3'b010; 
localparam FIR_SUM_PIPE   = 3'b011;
localparam FIR_OUTPUT     = 3'b100;          

// Sample buffer
(* ram_style = "distributed" *) reg signed [INPUT_WIDTH-1:0] sample_buffer [0:N_TAPS-1];

// DSP arrays
reg signed [MAC_WIDTH-1:0] mult_result [0:N_DSP-1];
(* use_dsp = "yes", dsp_areg = 1 *)
reg signed [ACC_WIDTH-1:0] accumulator [0:N_DSP-1];

// Running sum register (accumulates across N_DSP cycles)
reg signed [ACC_WIDTH-1:0] running_sum;
reg signed [ACC_WIDTH-1:0] final_sum;

// Delayed tlast for output
reg sample_consumed;
reg fifo_tlast_reg;

reg output_done;

integer i, j;

// =============================================================================
// SAMPLE BUFFER SHIFT REGISTER
// =============================================================================
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        for (i = 0; i < N_TAPS; i = i + 1) begin
            sample_buffer[i] <= 0;
        end
        sample_consumed <= 1'b1;
    end else begin
        // Shift new sample in when: IDLE state, valid data, and haven't consumed it yet
        if (fir_state == FIR_IDLE && mem_read_data_valid_reg && !sample_consumed) begin
            for (i = N_TAPS-1; i > 0; i = i - 1) begin
                sample_buffer[i] <= sample_buffer[i-1];
            end
            sample_buffer[0] <= fifo_sample;
            sample_consumed <= 1'b1;  // Mark as consumed
        end
        
        // When we read new data from FIFO, mark as not consumed
        if (read) begin
            sample_consumed <= 1'b0;
        end
    end
end

// =============================================================================
// MAIN FIR STATE MACHINE
// =============================================================================
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        fir_state <= FIR_IDLE;
        layer_count <= 0;
        sum_count <= 0;
        
        for (j = 0; j < N_DSP; j = j + 1) begin
            mult_result[j] <= 0;
            accumulator[j] <= 0;
        end
        
        running_sum <= 0;
        final_sum <= 0;
        fifo_tlast_reg <= 1'b0;
        
    end else begin
        case (fir_state)
            
            FIR_IDLE: begin
                // Wait for: coefficients loaded AND valid data AND sample consumed (shifted)
                if (coeffs_loaded && mem_read_data_valid_reg && sample_consumed) begin
                    fir_state <= FIR_MAC;
                    layer_count <= 0;
                    fifo_tlast_reg <= fifo_tlast;
                    for (j = 0; j < N_DSP; j = j + 1) begin
                        accumulator[j] <= 0;
                    end
                end
            end
            
            FIR_WAIT1: begin
                fir_state <= FIR_MAC;
            end
            
            FIR_MAC: begin
                // MULTIPLY-ACCUMULATE: acc = acc + (sample * coeff)
                // This pattern should infer DSP48 MACC mode
                for (j = 0; j < N_DSP; j = j + 1) begin
                    accumulator[j] <= accumulator[j] + (sample_buffer[layer_count * N_DSP + j] * coeff_mux[j]);
                end
                
                if (layer_count == N_LAYERS - 1) begin
                    // All layers processed, start summation
                    fir_state <= FIR_SUM_PIPE;
                    sum_count <= 0;
                    running_sum <= 0;
                end else begin
                    // Process next layer
                    layer_count <= layer_count + 1'b1;
                    fir_state <= FIR_WAIT1;
                end
            end
            
            FIR_SUM_PIPE: begin
                if (sum_count == 0) begin
                    running_sum <= accumulator[0];
                    sum_count <= 1;
                end else begin
                    running_sum <= running_sum + accumulator[sum_count];
                    
                    if (sum_count == N_DSP - 1) begin
                        final_sum <= running_sum + accumulator[N_DSP - 1];
                        fir_state <= FIR_OUTPUT;
                    end else begin
                        sum_count <= sum_count + 1'b1;
                    end
                end
            end
            
            FIR_OUTPUT: begin
                if (output_done && m00_axis_tready) begin
                    fir_state <= FIR_IDLE;
                end
            end
            
            default: fir_state <= FIR_IDLE;
        endcase
    end
end

// =============================================================================
// OUTPUT STAGE
// =============================================================================
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        m00_data_reg <= 0;
        m00_tlast_reg <= 1'b0;
        m00_axis_tvalid_reg <= 1'b0;
    end else begin
        if (fir_state == FIR_OUTPUT && !m00_axis_tvalid_reg) begin
            m00_data_reg <= {{(C_AXIS_TDATA_WIDTH-OUTPUT_WIDTH){final_sum[47]}}, final_sum[38:15]};
            m00_tlast_reg <= fifo_tlast_reg;
            m00_axis_tvalid_reg <= 1'b1;
            output_done <= 1'b1;
        end else if (m00_axis_tready && m00_axis_tvalid_reg) begin
            m00_axis_tvalid_reg <= 1'b0;
            output_done <= 1'b0;
        end
    end
end

// =============================================================================
// FIFO READ CONTROL - FIXED
// =============================================================================
always @* begin
    read = 1'b0;
    rd_ptr_next = rd_ptr_reg;
    rd_ptr_gray_next = rd_ptr_gray_reg;
    mem_read_data_valid_next = mem_read_data_valid_reg;

    if (coeffs_loaded) begin
        if (!mem_read_data_valid_reg) begin
            // No valid data - try to read from FIFO
            if (~empty) begin
                read = 1'b1;
                mem_read_data_valid_next = 1'b1;
                rd_ptr_next = rd_ptr_reg + 1;
                rd_ptr_gray_next = rd_ptr_next ^ (rd_ptr_next >> 1);
            end
            // else: FIFO empty, stay with valid=0
        end else if (sample_consumed) begin
            // Current sample has been consumed - get next one
            if (~empty) begin
                read = 1'b1;
                mem_read_data_valid_next = 1'b1;
                rd_ptr_next = rd_ptr_reg + 1;
                rd_ptr_gray_next = rd_ptr_next ^ (rd_ptr_next >> 1);
            end else begin
                // FIFO empty after consuming sample - invalidate data
                mem_read_data_valid_next = 1'b0;
            end
        end
        // else: valid data not yet consumed, keep valid=1
    end
end

always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        rd_ptr_reg <= {ADDR_WIDTH+1{1'b0}};
        rd_ptr_gray_reg <= {ADDR_WIDTH+1{1'b0}};
        mem_read_data_valid_reg <= 1'b0;
    end else begin
        rd_ptr_reg <= rd_ptr_next;
        rd_ptr_gray_reg <= rd_ptr_gray_next;
        mem_read_data_valid_reg <= mem_read_data_valid_next;
    end
    rd_addr_reg <= rd_ptr_next;
    if (read) begin
        mem_read_data_reg <= mem[rd_addr_reg[ADDR_WIDTH-1:0]];
    end
end
endmodule


