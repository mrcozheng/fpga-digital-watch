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
  // 1. Reset Logic: 'clr' takes absolute highest priority
  assign counter_rst = clr;

  // 2. Enable Logic:
  // In edit_mode, only enable if exactly ONE of inc or dec is pressed.
  // If both are pressed, it is an invalid event and the counter must hold.
  assign counter_en  = edit_mode ? (inc ^ dec) : tick;

  // 3. Direction Logic:
  // In edit_mode, 'inc' forces counting up.
  assign counter_up  = edit_mode && inc;

  // 4. Instantiation of the dependency module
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

  // 5. Borrow Out Logic:
  // Strictly matches the assertion definition: borrow_out == (tick_event && (count == 0))
  // Where tick_event is defined as: !edit_mode && tick && !clr
  always_comb begin
    borrow_out = (!edit_mode && tick && !clr && (count == '0));
  end
endmodule
