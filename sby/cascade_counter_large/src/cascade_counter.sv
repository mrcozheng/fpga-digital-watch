`timescale 1ns / 1ps
module cascade_counter #(
    parameter int N2 = 3,
    parameter int N1 = 4,
    parameter int N0 = 5,

    // Output port widths
    parameter int W2 = 2,
    parameter int W1 = 2,
    parameter int W0 = 3
) (
    input logic clk,
    input logic rst,
    input logic enable,
    output logic [W2-1:0] count2,
    output logic [W1-1:0] count1,
    output logic [W0-1:0] count0
);
  logic en1;
  logic en2;

  assign en1 = enable && (count0 == W0'(N0 - 1));
  assign en2 = en1 && (count1 == W1'(N1 - 1));

  // 2. Instantiate Stage 0 (Least Significant Counter)
  mod_n_counter #(
      .N(N0),
      .WIDTH(W0)
  ) counter_0 (
      .clk(clk),
      .rst(rst),
      .enable(enable),  // Moves on the master system enable
      .count(count0)
  );

  // 3. Instantiate Stage 1 (Middle Counter)
  mod_n_counter #(
      .N(N1),
      .WIDTH(W1)
  ) counter_1 (
      .clk(clk),
      .rst(rst),
      .enable(en1),  // Only moves when counter 0 rolls over
      .count(count1)
  );

  // 4. Instantiate Stage 2 (Most Significant Counter)
  mod_n_counter #(
      .N(N2),
      .WIDTH(W2)
  ) counter_2 (
      .clk(clk),
      .rst(rst),
      .enable(en2),  // Only moves when both counter 0 and counter 1 roll over
      .count(count2)
  );


endmodule
