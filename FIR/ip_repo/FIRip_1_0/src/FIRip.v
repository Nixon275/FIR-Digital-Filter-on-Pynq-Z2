`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: FIT CVUT
// Engineer: Matko Marjanac, Niko Sikic
// 
// Project Name: Custom FIR filter
// Target Devices: Pynq Z2
// Tool Versions: AMD Vivado Design Suite 2025.1
// 
// 
//////////////////////////////////////////////////////////////////////////////////


module FIRip #
(
    parameter ADDR_WIDTH = 12,                      // FIFO address width (depth = 2^12 = 4096)
    parameter C_AXIS_TDATA_WIDTH = 32,              // AXI Stream data width
    parameter integer N_TAPS = 128,                 // Total number of FIR taps
    parameter integer N_DSP = 16,                   // Number of parallel DSP slices
    parameter integer N_LAYERS = 8,                 // Number of time-multiplexed layers (N_TAPS/N_DSP)
    parameter integer COEFF_ADDR_WIDTH = 16,        // Coefficient BRAM address width
    parameter integer INPUT_WIDTH = 24,             // Input sample bit width
    parameter integer COEFF_WIDTH = 16,             // Coefficient bit width
    parameter integer OUTPUT_WIDTH = 24,            // Output sample bit width
    parameter integer MAC_WIDTH = COEFF_WIDTH + INPUT_WIDTH,        // Multiplier output width
    parameter integer ACC_WIDTH = MAC_WIDTH + 8,                    // Accumulator width (extra bits for sum)
    localparam integer DSP_W = $clog2(N_DSP),       // Bits needed to address DSP slices
    localparam integer LAYER_W = $clog2(N_LAYERS)   // Bits needed to address layers
)
(
    // AXI Stream slave interface (input samples from previous stage)
    input  wire                               s00_axis_aclk,      // Input clock domain
    input  wire                               s00_axis_aresetn,   // Active-low reset
    input  wire [C_AXIS_TDATA_WIDTH-1:0]      s00_axis_tdata,     // Input data
    input  wire [(C_AXIS_TDATA_WIDTH/8)-1:0]  s00_axis_tstrb,     // Byte enables
    input  wire                               s00_axis_tvalid,    // Data valid
    output wire                               s00_axis_tready,    // Ready to accept data
    input  wire                               s00_axis_tlast,     // End of packet

    // AXI Stream master interface (output filtered samples)
    input  wire                               m00_axis_aclk,      // Output clock domain
    input  wire                               m00_axis_aresetn,   // Active-low reset
    output wire [C_AXIS_TDATA_WIDTH-1:0]      m00_axis_tdata,     // Output data
    output wire [(C_AXIS_TDATA_WIDTH/8)-1:0]  m00_axis_tstrb,     // Byte enables
    output wire                               m00_axis_tvalid,    // Data valid
    input  wire                               m00_axis_tready,    // Downstream ready
    output wire                               m00_axis_tlast,     // End of packet

    // BRAM Port Interface (for reading filter coefficients)
    output wire                               coeff_bram_clk,     // BRAM clock
    output wire                               coeff_bram_en,      // BRAM enable
    output wire [COEFF_ADDR_WIDTH-1:0]        coeff_bram_addr,    // BRAM address
    input  wire [31:0]                        coeff_bram_dout,    // BRAM data out
    
    // AXI GPIO RESET from PS (Processing System)
    input wire                                reset_filter       // Software-triggered reset
);

// =============================================================================
// RESET_FILTER SYNCHRONIZER
// Purpose: Safely cross reset signal from PS GPIO into filter clock domain
// Uses 3-stage synchronizer chain to prevent metastability
// =============================================================================
reg reset_filter_sync1 = 1'b0;
reg reset_filter_sync2 = 1'b0;
reg reset_filter_sync3 = 1'b0;
wire reset_filter_pulse;

// Generate single-cycle pulse on rising edge of synchronized reset
assign reset_filter_pulse = reset_filter_sync2 & ~reset_filter_sync3;

always @(posedge m00_axis_aclk) begin
    if (~m00_axis_aresetn) begin
        reset_filter_sync1 <= 1'b0;
        reset_filter_sync2 <= 1'b0;
        reset_filter_sync3 <= 1'b0;
    end else begin
        // Three-stage synchronizer chain
        reset_filter_sync1 <= reset_filter;
        reset_filter_sync2 <= reset_filter_sync1;
        reset_filter_sync3 <= reset_filter_sync2;
    end
end

// =============================================================================
// ASYNC FIFO
// Purpose: Clock domain crossing between input and processing domains
// Uses Gray code pointers to safely synchronize between clock domains
// =============================================================================
localparam MEM_WIDTH = C_AXIS_TDATA_WIDTH + 1;  // Data + tlast bit

// Write domain pointers (s00_axis_aclk)
reg [ADDR_WIDTH:0] wr_ptr_reg = {ADDR_WIDTH+1{1'b0}}, wr_ptr_next;
reg [ADDR_WIDTH:0] wr_ptr_gray_reg = {ADDR_WIDTH+1{1'b0}}, wr_ptr_gray_next;
reg [ADDR_WIDTH:0] wr_addr_reg = {ADDR_WIDTH+1{1'b0}};

// Read domain pointers (m00_axis_aclk)
reg [ADDR_WIDTH:0] rd_ptr_reg = {ADDR_WIDTH+1{1'b0}}, rd_ptr_next;
reg [ADDR_WIDTH:0] rd_ptr_gray_reg = {ADDR_WIDTH+1{1'b0}}, rd_ptr_gray_next;
reg [ADDR_WIDTH:0] rd_addr_reg = {ADDR_WIDTH+1{1'b0}};

// Synchronized Gray code pointers
reg [ADDR_WIDTH:0] wr_ptr_gray_sync1_reg = {ADDR_WIDTH+1{1'b0}};
reg [ADDR_WIDTH:0] wr_ptr_gray_sync2_reg = {ADDR_WIDTH+1{1'b0}};
reg [ADDR_WIDTH:0] rd_ptr_gray_sync1_reg = {ADDR_WIDTH+1{1'b0}};
reg [ADDR_WIDTH:0] rd_ptr_gray_sync2_reg = {ADDR_WIDTH+1{1'b0}};

// Reset synchronization for both clock domains
reg s00_rst_sync1_reg = 1'b1;
reg s00_rst_sync2_reg = 1'b1;
reg s00_rst_sync3_reg = 1'b1;
reg m00_rst_sync1_reg = 1'b1;
reg m00_rst_sync2_reg = 1'b1;
reg m00_rst_sync3_reg = 1'b1;

// FIFO memory and data registers
reg [MEM_WIDTH-1:0] mem[(2**ADDR_WIDTH)-1:0];
reg [MEM_WIDTH-1:0] mem_read_data_reg = {MEM_WIDTH{1'b0}};
reg mem_read_data_valid_reg = 1'b0, mem_read_data_valid_next;
wire [MEM_WIDTH-1:0] mem_write_data;

// FIFO status flags and control
wire full;
wire empty;
reg write;
reg read;

// Pack tlast with data for storage
assign mem_write_data = {s00_axis_tlast, s00_axis_tdata};

// Full detection: Top 2 MSBs differ, rest match (standard async FIFO algorithm)
assign full = ((wr_ptr_gray_reg[ADDR_WIDTH] != rd_ptr_gray_sync2_reg[ADDR_WIDTH]) &&
               (wr_ptr_gray_reg[ADDR_WIDTH-1] != rd_ptr_gray_sync2_reg[ADDR_WIDTH-1]) &&
               (wr_ptr_gray_reg[ADDR_WIDTH-2:0] == rd_ptr_gray_sync2_reg[ADDR_WIDTH-2:0]));

// Empty detection: All bits of Gray pointers match
assign empty = rd_ptr_gray_reg == wr_ptr_gray_sync2_reg;

// Ready when not full and not in reset
assign s00_axis_tready = ~full & ~s00_rst_sync3_reg;

// -------------------------
// Reset synchronization for input (s00) clock domain
// -------------------------
always @(posedge s00_axis_aclk) begin
    if (!s00_axis_aresetn) begin
        s00_rst_sync1_reg <= 1'b1;
        s00_rst_sync2_reg <= 1'b1;
        s00_rst_sync3_reg <= 1'b1;
    end else begin
        s00_rst_sync1_reg <= 1'b0;
        // Combine local and cross-domain resets
        s00_rst_sync2_reg <= s00_rst_sync1_reg | m00_rst_sync1_reg | reset_filter;
        s00_rst_sync3_reg <= s00_rst_sync2_reg;
    end
end

// -------------------------
// Reset synchronization for output (m00) clock domain
// -------------------------
always @(posedge m00_axis_aclk) begin
    if (!m00_axis_aresetn) begin
        m00_rst_sync1_reg <= 1'b1;
        m00_rst_sync2_reg <= 1'b1;
        m00_rst_sync3_reg <= 1'b1;
    end else begin
        m00_rst_sync1_reg <= 1'b0;
        // Combine local and cross-domain resets
        m00_rst_sync2_reg <= s00_rst_sync1_reg | m00_rst_sync1_reg | reset_filter;
        m00_rst_sync3_reg <= m00_rst_sync2_reg;
    end
end

// -------------------------
// Write pointer logic (s00 clock domain)
// Combinational logic determines next write pointer
// -------------------------
always @* begin
    write = 1'b0;
    wr_ptr_next = wr_ptr_reg;
    wr_ptr_gray_next = wr_ptr_gray_reg;
    
    if (s00_axis_tvalid) begin
        if (~full) begin
            write = 1'b1;
            wr_ptr_next = wr_ptr_reg + 1;
            // Convert binary to Gray code: XOR with right-shifted version
            wr_ptr_gray_next = wr_ptr_next ^ (wr_ptr_next >> 1);
        end
    end
end

// -------------------------
// Write pointer registers and memory write
// -------------------------
always @(posedge s00_axis_aclk) begin
    if (s00_rst_sync3_reg) begin
        wr_ptr_reg <= {ADDR_WIDTH+1{1'b0}};
        wr_ptr_gray_reg <= {ADDR_WIDTH+1{1'b0}};
    end else begin
        wr_ptr_reg <= wr_ptr_next;
        wr_ptr_gray_reg <= wr_ptr_gray_next;
    end
    
    wr_addr_reg <= wr_ptr_next;
    
    // Write data to FIFO memory
    if (write) begin
        mem[wr_addr_reg[ADDR_WIDTH-1:0]] <= mem_write_data;
    end
end

// -------------------------
// Gray code pointer synchronization (s00 -> m00)
// Synchronize read pointer from m00 domain into s00 domain
// -------------------------
always @(posedge s00_axis_aclk) begin
    if (s00_rst_sync3_reg) begin
        rd_ptr_gray_sync1_reg <= {ADDR_WIDTH+1{1'b0}};
        rd_ptr_gray_sync2_reg <= {ADDR_WIDTH+1{1'b0}};
    end else begin
        rd_ptr_gray_sync1_reg <= rd_ptr_gray_reg;
        rd_ptr_gray_sync2_reg <= rd_ptr_gray_sync1_reg;
    end
end

// -------------------------
// Gray code pointer synchronization (m00 -> s00)
// Synchronize write pointer from s00 domain into m00 domain
// -------------------------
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
// Purpose: Load FIR coefficients from external BRAM into distributed BRAMs
// Each DSP slice gets its own coefficient memory for parallel access
// =============================================================================

// State machine for coefficient loading process
reg [2:0] coeff_state = 3'b000;
localparam COEFF_IDLE    = 3'b000;  // Waiting for reset pulse
localparam COEFF_WAIT1   = 3'b001;  // Wait state 1 (BRAM latency)
localparam COEFF_WAIT2   = 3'b010;  // Wait state 2 (BRAM latency)
localparam COEFF_WAIT3   = 3'b011;  // Wait state 3 (BRAM latency)
localparam COEFF_LOAD    = 3'b100;  // Loading coefficient
localparam COEFF_DONE    = 3'b101;  // All coefficients loaded

// Flag indicating coefficients are ready for filtering
(* direct_enable = "yes" *) wire coeffs_loaded;
assign coeffs_loaded = (coeff_state == COEFF_DONE);

// BRAM interface signals
reg [COEFF_ADDR_WIDTH-1:0] bram_addr = 0;
wire [31:0] bram_data;
assign bram_data = coeff_bram_dout;

// Connect BRAM ports
assign coeff_bram_clk = m00_axis_aclk;
assign coeff_bram_en = 1;
assign coeff_bram_addr = bram_addr;

// Counters for loading process
reg [COEFF_ADDR_WIDTH:0] write_index = 0;
reg [COEFF_ADDR_WIDTH:0] load_counter = 0;

// Coefficient read addresses for each DSP (not used in current implementation)
reg [$clog2(N_TAPS)-1:0] coeff_addr [0:N_DSP-1];

// Counters for time-multiplexing
reg [LAYER_W-1:0] layer_count;      // Current layer being processed
reg [LAYER_W-1:0] layer_pipe;       // Pipelined version for timing
reg [DSP_W-1:0] sum_count;          // Counter for accumulator tree sum
 
// Coefficient storage and access
wire signed [COEFF_WIDTH-1:0] coeff_mux [0:N_DSP-1];  // Coefficient outputs

// Control signals for distributed coefficient BRAMs
wire [N_DSP-1:0] coeff_we;                              // Write enable per DSP
wire [LAYER_W-1:0] coeff_wr_addr;                       // Write address (layer)
wire [LAYER_W-1:0] coeff_rd_addr;                       // Read address (layer)
wire signed [COEFF_WIDTH-1:0] coeff_wr_data;            // Coefficient data to write

// Common signals for all coefficient BRAMs
assign coeff_wr_data = $signed(coeff_bram_dout[15:0]);  // Extract 16-bit coefficient
assign coeff_wr_addr = (load_counter - 1) / N_DSP;      // Which layer (row)
assign coeff_rd_addr = layer_count;                      // Direct connection, no pipeline

// -------------------------
// Generate write enables for each DSP's coefficient BRAM
// Each DSP gets every N_DSP'th coefficient
// -------------------------
genvar dsp_idx;
generate
    for (dsp_idx = 0; dsp_idx < N_DSP; dsp_idx = dsp_idx + 1) begin : gen_we
        assign coeff_we[dsp_idx] = (coeff_state == COEFF_LOAD) && 
                                   (load_counter != 0) && 
                                   (((load_counter - 1) % N_DSP) == dsp_idx);
    end
endgenerate

// -------------------------
// Instantiate N_DSP coefficient BRAMs
// Each BRAM stores N_LAYERS coefficients (one per layer)
// -------------------------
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

// -------------------------
// Coefficient loading state machine
// Reads coefficients from external BRAM and distributes to DSP BRAMs
// -------------------------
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
                // Wait for software reset pulse
                if (reset_filter_pulse) begin
                    coeff_state <= COEFF_WAIT1;
                    load_counter <= 0;
                    bram_addr <= 0;
                    write_index <= 0;
                end
            end

            // Wait states to account for BRAM read latency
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
                // Generate next BRAM address (coefficients are at 4-byte boundaries)
                if (load_counter < N_TAPS) begin
                    bram_addr <= 4 * load_counter;
                end 
                
                load_counter <= load_counter + 1;
                
                // Done loading all coefficients
                if (load_counter == N_TAPS) begin
                    coeff_state <= COEFF_DONE;
                end else begin
                    // More coefficients to load, wait for BRAM read
                    coeff_state <= COEFF_WAIT1;
                end
            end
            
            COEFF_DONE: begin
                // Stay here until next reset pulse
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

// -------------------------
// Extract sample and tlast from FIFO output
// -------------------------
wire signed [INPUT_WIDTH-1:0] fifo_sample;
wire fifo_tlast;
assign fifo_sample = $signed(mem_read_data_reg[INPUT_WIDTH-1:0]);
assign fifo_tlast = mem_read_data_reg[C_AXIS_TDATA_WIDTH];

// -------------------------
// Output registers for filtered samples
// -------------------------
reg [C_AXIS_TDATA_WIDTH-1:0] m00_data_reg = 0;
reg m00_tlast_reg = 1'b0;
reg m00_axis_tvalid_reg = 1'b0;
reg m00_axis_tvalid_next;

// Output port assignments
assign m00_axis_tstrb = {(C_AXIS_TDATA_WIDTH/8){1'b1}};
assign m00_axis_tvalid = m00_axis_tvalid_reg;
assign m00_axis_tlast = m00_tlast_reg;
assign m00_axis_tdata = m00_data_reg;

// =============================================================================
// TIME-MULTIPLEXED FIR FILTER WITH PIPELINED ACCUMULATION
// Architecture: N_DSP parallel DSPs process N_LAYERS iterations per sample
// Total taps = N_DSP * N_LAYERS (e.g., 16 DSPs * 8 layers = 128 taps)
// =============================================================================

// FIR filter state machine
reg [2:0] fir_state;
localparam FIR_IDLE       = 3'b000;  // Waiting for sample
localparam FIR_WAIT1      = 3'b001;  // Pipeline wait 1
localparam FIR_WAIT2      = 3'b010;  // Pipeline wait 2
localparam FIR_WAIT3      = 3'b011;  // Pipeline wait 3 (sample data read)
localparam FIR_READ       = 3'b100;  // Reading samples from buffer
localparam FIR_MAC        = 3'b101;  // Multiply-accumulate operation
localparam FIR_SUM_PIPE   = 3'b110;  // Pipelined sum of all accumulators
localparam FIR_OUTPUT     = 3'b111;  // Output result

// Pre-computed base address to reduce fanout and improve timing
reg [$clog2(N_TAPS)-1:0] layer_base_addr;

// Registered sample reads to break timing path from address to MAC
reg signed [INPUT_WIDTH-1:0] sample_data [0:N_DSP-1];

// DSP arrays for parallel processing
(* use_dsp = "yes" *) reg signed [MAC_WIDTH-1:0] mult_result [0:N_DSP-1];
(* use_dsp = "yes" *) reg signed [ACC_WIDTH-1:0] accumulator [0:N_DSP-1];

// Running sum register for accumulator tree
reg signed [ACC_WIDTH-1:0] running_sum;
reg signed [ACC_WIDTH-1:0] final_sum;

// Control signals
reg sample_consumed;        // Flag: current sample has been consumed
reg fifo_tlast_reg;         // Registered tlast for output
reg output_done;            // Flag: output transaction complete

integer i, j;

// =============================================================================
// SAMPLE BUFFER SHIFT REGISTER
// Purpose: Stores last N_TAPS samples for FIR convolution
// Implemented as distributed RAM for parallel access by all DSP slices
// =============================================================================
(* ram_style = "distributed" *) reg signed [INPUT_WIDTH-1:0] sample_buffer [0:N_TAPS-1];

always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        // Clear buffer on reset
        for (i = 0; i < N_TAPS; i = i + 1) begin
            sample_buffer[i] <= 0;
        end
        sample_consumed <= 1'b1;
    end else begin
        // When idle and new sample available, shift it into buffer
        if (fir_state == FIR_IDLE && mem_read_data_valid_reg && !sample_consumed) begin
            // Shift all samples up by one position
            for (i = N_TAPS-1; i > 0; i = i - 1) begin
                sample_buffer[i] <= sample_buffer[i-1];
            end
            // Insert new sample at position 0
            sample_buffer[0] <= fifo_sample;
            sample_consumed <= 1'b1;
        end
        
        // Clear consumed flag when FIFO read occurs
        if (read) begin
            sample_consumed <= 1'b0;
        end
    end
end

// =============================================================================
// LAYER COUNT PIPELINE - SINGLE STAGE FOR BASE ADDRESS
// Purpose: Pipeline layer_count to improve timing (giving synthesizer more leaway)
// =============================================================================
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        layer_pipe <= 0;
    end else begin
        layer_pipe <= layer_count;
    end
end

// =============================================================================
// PRE-COMPUTE BASE ADDRESS
// Purpose: Reduces fanout by computing base address once per layer
// Base address = layer_count * N_DSP (using shift for efficiency)
// =============================================================================
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        layer_base_addr <= 0;
    end else begin
        // Compute base address using pipelined layer_count
        // Left shift by log2(N_DSP) is equivalent to multiply by N_DSP
        layer_base_addr <= layer_pipe << $clog2(N_DSP);
    end
end

// =============================================================================
// SAMPLE DATA READ STAGE
// Purpose: Break timing path from address calculation to MAC operation
// Registers sample data one cycle before MAC to improve timing closure
// =============================================================================
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        for (j = 0; j < N_DSP; j = j + 1) begin
            sample_data[j] <= 0;
        end
    end else if (fir_state == FIR_WAIT3) begin
        // Register N_DSP consecutive samples starting from base address
        // This happens one cycle before MAC operation
        for (j = 0; j < N_DSP; j = j + 1) begin
            sample_data[j] <= sample_buffer[layer_base_addr + j];
        end
    end
end

// =============================================================================
// MAIN FIR STATE MACHINE
// Algorithm:
// 1. Wait for new sample and coefficients loaded
// 2. For each layer (0 to N_LAYERS-1):
//    a. Read N_DSP samples from buffer
//    b. Multiply each sample by its coefficient
//    c. Accumulate results in N_DSP accumulators
// 3. Sum all N_DSP accumulators into final result
// 4. Output filtered sample
// =============================================================================
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        fir_state <= FIR_IDLE;
        layer_count <= 0;
        sum_count <= 0;
        
        // Clear DSP arrays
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
                // Start processing when coefficients loaded and sample ready
                if (coeffs_loaded && mem_read_data_valid_reg && sample_consumed) begin
                    fir_state <= FIR_WAIT1;
                    layer_count <= 0;
                    fifo_tlast_reg <= fifo_tlast;
                    // Clear accumulators for new sample
                    for (j = 0; j < N_DSP; j = j + 1) begin
                        accumulator[j] <= 0;
                    end
                end
            end
            
            // Pipeline wait states for timing optimization
            FIR_WAIT1: begin
                fir_state <= FIR_WAIT2;
            end
            
            FIR_WAIT2: begin
                fir_state <= FIR_WAIT3;
            end
            
            FIR_WAIT3: begin
                // Sample data is being registered this cycle
                fir_state <= FIR_READ;
            end
            
            FIR_READ: begin
                // Sample data now available in sample_data[] registers
                fir_state <= FIR_MAC;
            end
            
            FIR_MAC: begin
                // Multiply-Accumulate: sample[j] * coeff[j] + accumulator[j]
                // Uses pre-registered sample data to break timing path
                for (j = 0; j < N_DSP; j = j + 1) begin
                    accumulator[j] <= accumulator[j] + 
                        (sample_data[j] * coeff_mux[j]);
                end
                
                // Check if all layers have been processed
                if (layer_count == N_LAYERS - 1) begin
                    // All layers done, now sum all N_DSP accumulators
                    fir_state <= FIR_SUM_PIPE;
                    sum_count <= 0;
                    running_sum <= 0;
                end else begin
                    // More layers to process, increment and loop back
                    layer_count <= layer_count + 1'b1;
                    fir_state <= FIR_WAIT1;
                end
            end
            
            FIR_SUM_PIPE: begin
                // Pipelined tree summation of N_DSP accumulators
                // Reduces N_DSP partial sums to single final sum
                if (sum_count == 0) begin
                    // Initialize with first accumulator
                    running_sum <= accumulator[0];
                    sum_count <= 1;
                end else begin
                    // Add next accumulator to running sum
                    running_sum <= running_sum + accumulator[sum_count];
                    
                    // Check if this is the last accumulator
                    if (sum_count == N_DSP - 1) begin
                        // Compute final sum and move to output
                        final_sum <= running_sum + accumulator[N_DSP - 1];
                        fir_state <= FIR_OUTPUT;
                    end else begin
                        // More accumulators to sum
                        sum_count <= sum_count + 1'b1;
                    end
                end
            end
            
            FIR_OUTPUT: begin
                // Wait for output handshake to complete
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
// Purpose: Format and present filtered sample on AXI Stream master interface
// Includes bit selection for proper scaling and sign extension
// =============================================================================
always @(posedge m00_axis_aclk) begin
    if (m00_rst_sync3_reg) begin
        m00_data_reg <= 0;
        m00_tlast_reg <= 1'b0;
        m00_axis_tvalid_reg <= 1'b0;
        output_done <= 1'b0;
    end else begin
        // Present output when entering OUTPUT state and not already valid
        if (fir_state == FIR_OUTPUT && !m00_axis_tvalid_reg) begin
            // Extract output bits with sign extension
            // final_sum is ACC_WIDTH bits (48 bits typical)
            // Extract bits [38:15] to get 24-bit output with proper scaling
            // Sign-extend to fill C_AXIS_TDATA_WIDTH
            m00_data_reg <= {{(C_AXIS_TDATA_WIDTH-OUTPUT_WIDTH){final_sum[47]}}, final_sum[38:15]};
            m00_tlast_reg <= fifo_tlast_reg;
            m00_axis_tvalid_reg <= 1'b1;
            output_done <= 1'b1;
        end else if (m00_axis_tready && m00_axis_tvalid_reg) begin
            // Handshake completed, clear valid
            m00_axis_tvalid_reg <= 1'b0;
            output_done <= 1'b0;
        end
    end
end

// =============================================================================
// FIFO READ CONTROL
// Purpose: Manage reading samples from async FIFO
// Ensures new sample is read when filter is ready and FIFO has data
// =============================================================================
always @* begin
    // Default: no read
    read = 1'b0;
    rd_ptr_next = rd_ptr_reg;
    rd_ptr_gray_next = rd_ptr_gray_reg;
    mem_read_data_valid_next = mem_read_data_valid_reg;

    // Only read if coefficients are loaded
    if (coeffs_loaded) begin
        if (!mem_read_data_valid_reg) begin
            // No valid data in read register, try to read from FIFO
            if (~empty) begin
                read = 1'b1;
                mem_read_data_valid_next = 1'b1;
                rd_ptr_next = rd_ptr_reg + 1;
                // Convert next binary pointer to Gray code
                rd_ptr_gray_next = rd_ptr_next ^ (rd_ptr_next >> 1);
            end
        end else if (sample_consumed) begin
            // Current sample consumed, get next sample
            if (~empty) begin
                read = 1'b1;
                mem_read_data_valid_next = 1'b1;
                rd_ptr_next = rd_ptr_reg + 1;
                rd_ptr_gray_next = rd_ptr_next ^ (rd_ptr_next >> 1);
            end else begin
                // FIFO empty, invalidate read data
                mem_read_data_valid_next = 1'b0;
            end
        end
    end
end

// -------------------------
// FIFO read pointer registers and memory read
// -------------------------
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
    
    // Update read address for next cycle
    rd_addr_reg <= rd_ptr_next;
    
    // Read data from FIFO memory
    if (read) begin
        mem_read_data_reg <= mem[rd_addr_reg[ADDR_WIDTH-1:0]];
    end
end

endmodule