`timescale 1ns / 1ps
module button_auto_repeat #(
    parameter int HOLD_CYCLES   = 50_000_000,
    // REPEAT_CYCLES must be smaller than HOLD_CYCLES
    parameter int REPEAT_CYCLES = 5_000_000
) (
    input  logic clk,
    input  logic button,
    output logic pulse
);


  localparam int QUALCYCLES = HOLD_CYCLES - REPEAT_CYCLES + 1;

  logic rise;
  logic held;
  logic pulse_train;

  // Immediate Edge Detection
  rising_edge_detector edge_det (
      .clk(clk),
      .sig_in(button),
      .rise(rise)
  );

  // Hold Detection using QUALCYCLES threshold
  button_hold_detect #(
      .HOLD_CYCLES(QUALCYCLES)
  ) hold_detector (
      .clk(clk),
      .button(button),
      .held(held)
  );

  // 3. Rate Generator using the REPEAT_CYCLES period
  // Pulses every REPEAT_CYCLES
  restartable_rate_generator #(
      .CYCLE_COUNT(REPEAT_CYCLES)
  ) gen_pulse (
      .clk (clk),
      .run (held),
      .tick(pulse_train)
  );

  // 4. Combinational Output
  // Pulses either when the button is pushed or on pulse_train
  assign pulse = rise | (button & pulse_train);
endmodule
