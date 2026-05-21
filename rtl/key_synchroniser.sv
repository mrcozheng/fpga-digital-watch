`timescale 1ns / 1ps
module key_synchroniser (
    input logic clk,
    input logic [3:0] key_n,  // active -low , asynchronous
    output logic [3:0] key_sync = 4'b0000  // active -high , synchronised
);

  logic [3:0] q1 = 4'b0000;
  always_ff @(posedge clk) begin
    // Invert the input and capture
    q1 <= ~key_n;
    key_sync <= q1;
  end
endmodule
