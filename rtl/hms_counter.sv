
`timescale 1ns / 1ps
module hms_counter #(
    parameter int N_HOURS   = 24,  // number of hours
    parameter int N_MINUTES = 60,  // number of minutes
    parameter int N_SECONDS = 60,  // number of seconds
    // Output port widths
    parameter int W_HOURS   = 5,
    parameter int W_MINUTES = 6,
    parameter int W_SECONDS = 6
) (
    input logic clk,
    input logic enable,
    output logic [W_HOURS -1:0] hours = '0,
    output logic [W_MINUTES -1:0] minutes = '0,
    output logic [W_SECONDS -1:0] seconds = '0
);
  // Calculate rollover conditions
  // A rollover happens when we are at the MAX value AND the counter is currently enabled
  logic second_rollover;
  logic minute_rollover;
  logic hour_rollover;

  localparam logic [W_MINUTES -1:0] MaxMinutes = W_MINUTES'(N_MINUTES - 1);
  localparam logic [W_SECONDS -1:0] MaxSeconds = W_SECONDS'(N_SECONDS - 1);
  localparam logic [W_HOURS -1:0] MaxHours = W_HOURS'(N_HOURS - 1);

  assign second_rollover = enable && (seconds == MaxSeconds);
  assign minute_rollover = second_rollover && (minutes == MaxMinutes);
  assign hour_rollover   = minute_rollover && (hours == MaxHours);

  always_ff @(posedge clk) begin
    if (enable) begin
      // --- Seconds Counter ---
      if (second_rollover) seconds <= '0;
      else seconds <= seconds + 1'b1;

      // --- Minutes Counter ---
      if (second_rollover) begin
        if (minute_rollover) minutes <= '0;
        else minutes <= minutes + 1'b1;
      end

      // --- Hours Counter ---
      if (minute_rollover) begin
        if (hour_rollover) hours <= '0;
        else hours <= hours + 1'b1;
      end
    end
    // If enable is low, all registers implicitly retain their values
  end
endmodule
