`timescale 1ns / 1ps

module stopwatch_control (
    input  logic clk,
    input  logic rise_start_stop,
    input  logic rise_lap,
    output logic counter_rst = '0,
    output logic counter_enable = '0,
    output logic lap_hold = '0
);

  // Internal signals for next state
  logic next_counter_rst;
  logic next_counter_enable;
  logic next_lap_hold;

  // Filter out simultaneous button presses
  logic valid_start_stop;
  logic valid_lap;

  assign valid_start_stop    = rise_start_stop && !rise_lap;
  assign valid_lap           = rise_lap && !rise_start_stop;

  // --------------------------------------------------------
  // Next-State Logic
  // --------------------------------------------------------

  // 1. counter_rst (single assign)
  // Asserts only if stopped (enable=0), live display (hold=0), and the Lap/Reset button is pressed.
  assign next_counter_rst    = (!counter_enable && !lap_hold && valid_lap);

  // 2. counter_enable (single assign)
  // Toggles between running and stopped on a valid Start/Stop press.
  assign next_counter_enable = valid_start_stop ? ~counter_enable : counter_enable;

  // 3. lap_hold (always_comb block)
  // Handles the freezing and unfreezing of the display.
  always_comb begin
    next_lap_hold = lap_hold;  // Default is to maintain current state

    if (valid_lap) begin
      if (counter_enable) begin
        // If running: toggle between frozen and live
        next_lap_hold = ~lap_hold;
      end else begin
        // If stopped: lap button unfreezes if frozen (and resets if live, handled above)
        // In both stopped cases, the next hold state is live (0)
        next_lap_hold = 1'b0;
      end
    end
  end

  // --------------------------------------------------------
  // Sequential State Update
  // --------------------------------------------------------
  always_ff @(posedge clk) begin
    counter_rst    <= next_counter_rst;
    counter_enable <= next_counter_enable;
    lap_hold       <= next_lap_hold;
  end

endmodule
