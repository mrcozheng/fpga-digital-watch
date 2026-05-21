`timescale 1ns / 1ps
module editable_countdown #(
    parameter int MAX   = 59,
    parameter int WIDTH = 6
) (
    input logic clk,
    input logic clr,
    input logic tick,
    input logic edit_mode,
    input logic inc,
    input logic dec,
    output logic [WIDTH -1:0] count,
    output logic borrow_out
);
  logic counter_rst;
  logic counter_en;
  logic counter_up;
  assign counter_rst = clr;

  // 2. Enable Logic:
  // In edit_mode, only enable if exactly ONE of inc or dec is pressed.
  // If both are pressed, it is an invalid event and the counter must hold.
  assign counter_en  = edit_mode ? (inc ^ dec) : tick;
  assign counter_up  = edit_mode && inc;

  up_down_counter_rst #(
      .MAX  (MAX),
      .WIDTH(WIDTH)
  ) counter_inst (
      .clk   (clk),
      .rst   (counter_rst),
      .enable(counter_en),
      .up    (counter_up),
      .count (count)
  );
  always_comb begin
    borrow_out = (!edit_mode && tick && !clr && (count == '0));
  end
endmodule
