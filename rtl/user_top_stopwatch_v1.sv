// ------------------------------------------------------------------
// WARNING: This file is used by the automated test suite. Do not
// modify it.
//
// This file also serves as a template for your own designs. To use
// it:
//   1. Copy the entire contents into a new file with a descriptive
//      name.
//   2. Delete the test logic below and replace it with your own
//      code.
//   3. In top_de1_soc, change the module name from user_top to your
//      new module name.
//
//   The board wrapper sets CYCLES_PER_SECOND; use this parameter in
//   your design wherever timing is needed.
// ------------------------------------------------------------------
`timescale 1ns / 1ps

module user_top_stopwatch_v1 #(
    /* verilator lint_off UNUSED */
    parameter int CYCLES_PER_SECOND = 50_000_000
    /* verilator lint_on UNUSED */
) (
    input logic clk,
    /* verilator lint_off UNUSED */
    input logic [3:0] button,
    input logic [9:0] sw,
    /* verilator lint_on UNUSED */
    output logic [9:0] led,
    output logic [6:0] hours_disp,
    output logic [6:0] minutes_disp,
    output logic [6:0] seconds_disp,
    output logic blank_hours,
    output logic blank_minutes,
    output logic blank_seconds
);
  // Preserve the original switch-to-LED visualization logic to prevent UNUSED warnings for sw
  assign led = clk ? sw : ~sw;

  // The stopwatch display fields are always active (never blanked)
  assign blank_hours = 1'b0;
  assign blank_minutes = 1'b0;
  assign blank_seconds = 1'b0;

  // -------------------------
  // Input Processing & Edges
  // -------------------------
  logic rise_start_stop_raw;
  logic rise_lap_raw;
  logic rise_start_stop;
  logic rise_lap;

  // Capture input edges for button[0] (Start/Stop)
  rising_edge_detector #() u_edge_start_stop (
      .clk   (clk),
      .sig_in(button[0]),
      .rise  (rise_start_stop_raw)
  );

  // Capture input edges for button[1] (Lap/Reset)
  rising_edge_detector #() u_edge_lap_reset (
      .clk   (clk),
      .sig_in(button[1]),
      .rise  (rise_lap_raw)
  );

  // Ignore both actions if button[0] and button[1] are pressed on the same clock edge
  always_comb begin
    if (rise_start_stop_raw && rise_lap_raw) begin
      rise_start_stop = 1'b0;
      rise_lap        = 1'b0;
    end else begin
      rise_start_stop = rise_start_stop_raw;
      rise_lap        = rise_lap_raw;
    end
  end

  // -------------------------
  // Control & FSM Interface
  // -------------------------
  logic control_rst;
  logic counter_enable;
  logic lap_hold;

  stopwatch_control #() u_control (
      .clk            (clk),
      .rise_start_stop(rise_start_stop),
      .rise_lap       (rise_lap),
      .counter_rst    (control_rst),
      .counter_enable (counter_enable),
      .lap_hold       (lap_hold)
  );

  // -------------------------
  // Counter & Display Pipeline
  // -------------------------
  logic [6:0] minutes;
  logic [5:0] seconds;
  logic [6:0] centiseconds;

  stopwatch_counter #(
      .CYCLES_PER_SECOND(CYCLES_PER_SECOND)
  ) u_counter (
      .clk         (clk),
      .rst         (control_rst),
      .enable      (counter_enable),
      .minutes     (minutes),
      .seconds     (seconds),
      .centiseconds(centiseconds)
  );

  // Snapshot MUX handles display freezing (on hold) while preserving counter execution
  snapshot_mux #(
      .WIDTH(21)
  ) u_mux (
      .clk (clk),
      .hold(lap_hold),
      .d   ({minutes, {1'b0, seconds}, centiseconds}),
      .q   ({hours_disp, minutes_disp, seconds_disp})
  );

endmodule
