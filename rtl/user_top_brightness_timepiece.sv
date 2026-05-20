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

module user_top_brightness_timepiece #(
    /* verilator lint_off UNUSED */
    parameter int CYCLES_PER_SECOND = 50_000_000
    /* verilator lint_on UNUSED */
) (
    input logic clk,
    input logic [3:0] button,
    input logic [9:0] sw,
    output logic [9:0] led,
    output logic [6:0] hours_disp,
    output logic [6:0] minutes_disp,
    output logic [6:0] seconds_disp,
    output logic blank_hours,
    output logic blank_minutes,
    output logic blank_seconds
);
  // ------------------------------------------------------------------
  // PWM Timebase Parameters & Thresholds
  // ------------------------------------------------------------------
  // 1 ms period calculation
  localparam int PWMPERIOD = CYCLES_PER_SECOND / 1000;
  // Guard calculation ensures width is at least 1 bit
  localparam int PWMWIDTH = (PWMPERIOD > 1) ? $clog2(PWMPERIOD) : 1;

  // Explicitly size thresholds to match PWM_WIDTH bits to prevent Yosys linting/cast errors
  localparam logic [PWMWIDTH-1:0] THRESHOLDDIM = PWMWIDTH'(PWMPERIOD / 8);  // 12.5%
  localparam logic [PWMWIDTH-1:0] THRESHOLDLOW = PWMWIDTH'(PWMPERIOD / 4);  // 25%
  localparam logic [PWMWIDTH-1:0] THRESHOLDMEDIUM = PWMWIDTH'(PWMPERIOD / 2);  // 50%

  logic [PWMWIDTH-1:0] pwm_count;
  logic pwm_en;

  // ------------------------------------------------------------------
  // PWM Counter Instantiation
  // ------------------------------------------------------------------
  mod_n_counter #(
      .N(PWMPERIOD),
      .WIDTH(PWMWIDTH)
  ) u_pwm_counter (
      .clk(clk),
      .rst(1'b0),     // Runs continuously without manual reset
      .enable(1'b1),
      .count(pwm_count)
  );

  // ------------------------------------------------------------------
  // Duty Cycle Selector Logic (Yosys Compliant Syntax)
  // ------------------------------------------------------------------
  logic [1:0] brightness_sel;
  assign brightness_sel = sw[9:8];
  always_comb begin
    case (brightness_sel)
      2'b00:   pwm_en = (pwm_count < THRESHOLDDIM);  // Dim: 12.5%
      2'b01:   pwm_en = (pwm_count < THRESHOLDLOW);  // Low: 25%
      2'b11:   pwm_en = (pwm_count < THRESHOLDMEDIUM);  // Medium: 50%
      2'b10:   pwm_en = 1'b1;  // Full: 100% (Direct bypass prevents overflow)
      default: pwm_en = 1'b1;
    endcase
  end

  // ------------------------------------------------------------------
  // Core user_top Instantiation
  // ------------------------------------------------------------------
  logic ut_blank_hours;
  logic ut_blank_minutes;
  logic ut_blank_seconds;

  user_top_timepiece_v1 #(
      .CYCLES_PER_SECOND(CYCLES_PER_SECOND)
  ) u_user_top (
      .clk(clk),
      .button(button),
      .sw(sw),
      .led(led),
      .hours_disp(hours_disp),
      .minutes_disp(minutes_disp),
      .seconds_disp(seconds_disp),
      .blank_hours(ut_blank_hours),
      .blank_minutes(ut_blank_minutes),
      .blank_seconds(ut_blank_seconds)
  );

  // ------------------------------------------------------------------
  // Blanking Signal Modulation
  // ------------------------------------------------------------------
  assign blank_hours   = ut_blank_hours || !pwm_en;
  assign blank_minutes = ut_blank_minutes || !pwm_en;
  assign blank_seconds = ut_blank_seconds || !pwm_en;
endmodule
