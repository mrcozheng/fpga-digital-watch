`timescale 1ns / 1ps
module key_synchroniser (
    input logic clk,
    // Initialise flip-flops to zero as per requirements
    input logic [3:0] key_n,  // active -low , asynchronous
    output logic [3:0] key_sync = 4'b0000  // active -high , synchronised
);

  // Initialise flip-flops to zero as per requirements
  logic [3:0] q1 = 4'b0000;

  // Use a non-blocking assignment in a single block for the cascade
  always_ff @(posedge clk) begin
    // Stage 1: Invert the input and capture
    q1 <= ~key_n;

    // Stage 2: Capture Stage 1 to yield the synchronised output
    key_sync <= q1;
  end
endmodule
