`timescale 1ns / 1ps
module edit_mode_selector #(
    parameter int HOLD_CYCLES = 50_000_000
) (
    input logic clk,
    input logic button,
    output logic [2:0] mode_enable
);

  logic long_press;
  button_hold_pulse #(
      .HOLD_CYCLES(HOLD_CYCLES)
  ) u_hold_pulse (
      .clk(clk),
      .button(button),
      .pulse(long_press)
  );
  logic press;
  rising_edge_detector u_detector (
      .clk(clk),
      .sig_in(button),
      .rise(press)
  );

  logic armed;
  logic disarm;
  arming_latch u_latch (
      .clk(clk),
      .arm(long_press),
      .disarm(disarm),
      .armed(armed)
  );

  logic reset_counter;
  logic enable_counter;
  logic [1:0] count;
  mod_n_counter #(
      .N(3),
      .WIDTH(2)
  ) u_mod_3_counter (
      .clk(clk),
      .rst(reset_counter),
      .enable(enable_counter),
      .count(count)
  );

  // Counter runs only while armed ; resets when disarmed
  // We use the inverse of armed to keep the counter at 0 when idle
  // The counter only advances on a short press if we are already in edit mode
  assign enable_counter = armed && press;  // Fill this in
  assign reset_counter = !armed;  // Fill this in

  // Disarm on the press that steps past the last mode (count 2 -> 0)
  // Note: enable_counter already includes 'armed' and 'press' logic
  assign disarm = enable_counter && (count == 2'd2);  // Fill this in

  // Output logic
  assign mode_enable = armed ? (3'b001 << count) : 3'b000;

endmodule
