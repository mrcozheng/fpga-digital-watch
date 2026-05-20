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

module user_top_timer_v1 #(
    /* verilator lint_off UNUSEDSIGNAL */
    parameter int CYCLES_PER_SECOND = 50_000_000
    /* verilator lint_on UNUSEDSIGNAL */
) (
`ifdef FORMAL
    output logic probe_running,
    output logic [2:0] probe_mode_enable,
`endif
    input logic clk,
    /* verilator lint_off UNUSEDSIGNAL */
    input logic [3:0] button,
    input logic [9:0] sw,
    /* verilator lint_on UNUSEDSIGNAL */
    output logic [9:0] led,
    output logic [6:0] hours_disp,
    output logic [6:0] minutes_disp,
    output logic [6:0] seconds_disp,
    output logic blank_hours,
    output logic blank_minutes,
    output logic blank_seconds

);

  assign led = 10'b0;

  // -------------------------
  // Core Timer State & Checks
  // -------------------------
  logic [4:0] hours;
  logic [5:0] minutes;
  logic [5:0] seconds;

  logic is_running = 1'b0;  // Starts in stopped mode
  logic timer_is_zero;

  // The timer is strictly zero when all components are zero
  assign timer_is_zero = (hours == 5'd0) && (minutes == 6'd0) && (seconds == 6'd0);

  // -------------------------
  // Input Processing
  // -------------------------
  logic btn0_press;

  // Edge detector exclusively for Start/Pause toggling
  rising_edge_detector u_edge_btn0 (
      .clk   (clk),
      .sig_in(button[0]),
      .rise  (btn0_press)
  );

  // -------------------------
  // Mode Selection (Set Mode)
  // -------------------------
  logic [2:0] mode_enable;
  logic is_editing;
  logic edit_btn;

  assign is_editing = |mode_enable;

  // Ensure Set mode cannot be entered while the timer is running
  assign edit_btn   = button[3] && !is_running;

  edit_mode_selector #(
      .HOLD_CYCLES(CYCLES_PER_SECOND)
  ) u_mode_selector (
      .clk        (clk),
      .button     (edit_btn),
      .mode_enable(mode_enable)
  );

  // -------------------------
  // FSM Control for is_running
  // -------------------------
  logic start_pause_event;
  assign start_pause_event = btn0_press && !is_editing;

  always_ff @(posedge clk) begin
    if (is_running) begin
      // FIX: Added 'is_editing' so if both modes trigger simultaneously,
      // the running state gracefully exits on the subsequent clock cycle 
      // (satisfying the 1-cycle grace assertion).
      if (timer_is_zero || start_pause_event || is_editing) begin
        is_running <= 1'b0;
      end
    end else begin
      // Only start if not in edit mode AND we have a start event
      if (start_pause_event && !timer_is_zero) begin
        is_running <= 1'b1;
      end
    end
  end

  // -------------------------
  // Timebase Generation
  // -------------------------
  logic tick_1hz;

  // Generates 1 Hz tick. 'is_running' serves as the 'run' signal.
  restartable_rate_generator #(
      .CYCLE_COUNT(CYCLES_PER_SECOND)
  ) u_rate_1hz (
      .clk (clk),
      .run (is_running),
      .tick(tick_1hz)
  );

  // -------------------------
  // Auto-Repeat for Edit Mode
  // -------------------------
  logic inc_pulse, dec_pulse;

  button_auto_repeat #(
      .HOLD_CYCLES  (CYCLES_PER_SECOND / 2),
      .REPEAT_CYCLES(CYCLES_PER_SECOND / 10)
  ) u_inc_btn (
      .clk   (clk),
      .button(button[1]),
      .pulse (inc_pulse)
  );

  button_auto_repeat #(
      .HOLD_CYCLES  (CYCLES_PER_SECOND / 2),
      .REPEAT_CYCLES(CYCLES_PER_SECOND / 10)
  ) u_dec_btn (
      .clk   (clk),
      .button(button[0]),
      .pulse (dec_pulse)
  );

  // -------------------------
  // Countdown Logic (Cascaded)
  // -------------------------
  /* verilator lint_off UNUSEDSIGNAL */
  logic sec_borrow, min_borrow, hr_borrow;
  /* verilator lint_on UNUSEDSIGNAL */
  editable_countdown #(
      .MAX  (59),
      .WIDTH(6)
  ) u_sec (
      // FIX: Gating tick_1hz with is_running prevents delayed phantom ticks 
      // from the rate generator from bypassing the paused state!
      .clk       (clk),
      .clr       (1'b0),
      .tick      (tick_1hz && is_running),
      .edit_mode (mode_enable[0]),
      .inc       (inc_pulse && mode_enable[0]),
      .dec       (dec_pulse && mode_enable[0]),
      .count     (seconds),
      .borrow_out(sec_borrow)
  );

  editable_countdown #(
      .MAX  (59),
      .WIDTH(6)
  ) u_min (
      .clk       (clk),
      .clr       (1'b0),
      .tick      (sec_borrow),
      .edit_mode (mode_enable[1]),
      .inc       (inc_pulse && mode_enable[1]),
      .dec       (dec_pulse && mode_enable[1]),
      .count     (minutes),
      .borrow_out(min_borrow)
  );

  editable_countdown #(
      .MAX  (23),
      .WIDTH(5)
  ) u_hr (
      .clk       (clk),
      .clr       (1'b0),
      .tick      (min_borrow),
      .edit_mode (mode_enable[2]),
      .inc       (inc_pulse && mode_enable[2]),
      .dec       (dec_pulse && mode_enable[2]),
      .count     (hours),
      .borrow_out(hr_borrow)
  );

  // -------------------------
  // Displays & Blanking
  // -------------------------
  assign hours_disp   = {2'b00, hours};
  assign minutes_disp = {1'b0, minutes};
  assign seconds_disp = {1'b0, seconds};

  logic pwm_out;

  // 2 Hz flashing frequency with an 80% visibility duty cycle
  pwm_generator #(
      .PERIOD_CYCLES(CYCLES_PER_SECOND / 2),
      .DUTY_CYCLES  (CYCLES_PER_SECOND / 10)  // High for 20% -> Blanks 20% -> Visible 80%
  ) u_pwm (
      .clk    (clk),
      .rst    (1'b0),
      .pwm_out(pwm_out)
  );

  assign blank_hours   = mode_enable[2] && pwm_out;
  assign blank_minutes = mode_enable[1] && pwm_out;
  assign blank_seconds = mode_enable[0] && pwm_out;
`ifdef FORMAL
  assign probe_running = is_running;
  assign probe_mode_enable = mode_enable;
`endif

endmodule
