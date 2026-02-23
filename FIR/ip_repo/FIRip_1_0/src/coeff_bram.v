`timescale 1ns / 1ps

// =============================================================================
// SIMPLE COEFFICIENT BRAM - GUARANTEED INFERENCE
// =============================================================================
// It's a basic single-port RAM with synchronous read
// Instantiate this N_DSP times in your main module

module coeff_bram #(
    parameter DEPTH = 32,           // Number of coefficients (N_LAYERS)
    parameter WIDTH = 16,           // Coefficient width
    parameter ADDR_WIDTH = 5        // $clog2(DEPTH)
)(
    input wire clk,
    input wire we,                  // Write enable
    input wire [ADDR_WIDTH-1:0] wr_addr,    // Write address
    input wire [ADDR_WIDTH-1:0] rd_addr,    // Read address  
    input wire signed [WIDTH-1:0] wr_data,  // Write data
    output reg signed [WIDTH-1:0] rd_data   // Read data (registered output)
);

    // The actual BRAM - this pattern WILL infer block RAM
    (* ram_style = "block" *) reg signed [WIDTH-1:0] mem [0:DEPTH-1];
    
    // Synchronous read and write
    always @(posedge clk) begin
        if (we) begin
            mem[wr_addr] <= wr_data;
        end
        rd_data <= mem[rd_addr];  // Registered read = BRAM inference
    end

endmodule
