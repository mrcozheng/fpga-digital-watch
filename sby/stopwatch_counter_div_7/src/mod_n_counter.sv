`timescale 1ns / 1ps
module mod_n_counter #(
    parameter int N = 4,
    parameter int WIDTH = 2
) (
    input logic clk,
    input logic rst,
    input logic enable,
    output logic [WIDTH -1:0] count = '0
);
  // Pre-calculate the wrap-around point in a width-safe way
  localparam logic [WIDTH-1:0] MAXVAL = WIDTH'(N - 1);
  logic [WIDTH-1:0] next_count;

  // Combinational logic for the next value
  always_comb begin
    if (count >= MAXVAL) begin
      next_count = '0;
    end else begin
      next_count = count + 1'b1;
    end
  end

  // Sequential block with rst priority
  always_ff @(posedge clk) begin
    if (rst) begin
      count <= '0;
    end else if (enable) begin
      count <= next_count;
    end
  end
endmodule
