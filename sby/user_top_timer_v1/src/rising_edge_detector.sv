`timescale 1ns / 1ps
module rising_edge_detector (
    input  logic clk,
    input  logic sig_in,
    output logic rise
);
  logic sig_q;

  // This flip-flop captures the state of sig_in on the clock edge.
  // If sig_in is high at the clock edge, sig_q becomes high.
  always_ff @(posedge clk) begin
    sig_q <= sig_in;
  end

  // The output logic:
  // 1. sig_in must be high (the 'as soon as sig_in returns low' condition)
  // 2. sig_q must be low (meaning the clock hasn't captured the high value yet)
  assign rise = sig_in && !sig_q;
endmodule
