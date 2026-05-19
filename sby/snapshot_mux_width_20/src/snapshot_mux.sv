`timescale 1ns / 1ps

module snapshot_mux #(
    parameter int WIDTH = 1
) (
    input  logic              clk,
    input  logic              hold,
    input  logic [WIDTH -1:0] d,
    output logic [WIDTH -1:0] q
);

  // Internal register to lock in the sampled data
  // Initialize the internal register directly to 0 at power-up
  logic [WIDTH-1:0] d_frozen = '0;

  // 1. Sampling & Feedback Loop (Input Mux + D-FF)
  // When hold is low, the flip-flop continuously samples 'd' on every rising edge.
  // The moment hold goes high, the loop closes, causing the flip-flop to
  // recirculate 'd_frozen' and ignore any subsequent changes on 'd'.
  always_ff @(posedge clk) begin
    if (!hold) begin
      d_frozen <= d;
    end
    // Implicit else: d_frozen <= d_frozen;
  end
  //assign q = hold ? d_frozen : d;
  // 2. Combinational Output Selection (Output Mux)
  // When hold is low, 'd' routes directly to 'q' asynchronously.
  // When hold is high, 'q' instantly snaps to the value stored in 'd_frozen'.
  always_comb begin
    if (hold) begin
      q = d_frozen;
    end else begin
      q = d;
    end
  end

endmodule
