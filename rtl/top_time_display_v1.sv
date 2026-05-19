`timescale 1ns / 1ps
module top_time_display_v1 #(
    parameter int CYCLES_PER_SECOND = 50_000_000
) (
    input logic CLOCK_50,
    input logic [1:0] SW,
    output logic [6:0] HEX5,
    output logic [6:0] HEX4,
    output logic [6:0] HEX3,
    output logic [6:0] HEX2,
    output logic [6:0] HEX1,
    output logic [6:0] HEX0
);
  // --- Internal Signals ---
  logic tick_1hz, tick_25hz, tick_1khz;
  logic hms_enable;

  logic [4:0] hours;
  logic [5:0] minutes, seconds;

  logic [3:0] h_tens, h_ones;
  logic [3:0] m_tens, m_ones;
  logic [3:0] s_tens, s_ones;

  // --- Rate Generators ---
  // Gating the 'run' signal with SW ensures each generator resets when selected.

  // 1 Hz Rate Generator
  restartable_rate_generator #(
      .CYCLE_COUNT(CYCLES_PER_SECOND)
  ) gen_1hz (
      .clk (CLOCK_50),
      .run (SW == 2'b00),  // Reset unless selected
      .tick(tick_1hz)
  );

  // 25 Hz Rate Generator
  restartable_rate_generator #(
      .CYCLE_COUNT(CYCLES_PER_SECOND / 25)
  ) gen_25hz (
      .clk (CLOCK_50),
      .run (SW == 2'b01),  // Reset unless selected
      .tick(tick_25hz)
  );

  // 1 kHz Rate Generator
  restartable_rate_generator #(
      // Simulation-safe CYCLE_COUNT calculation
      .CYCLE_COUNT((CYCLES_PER_SECOND >= 1000) ? (CYCLES_PER_SECOND / 1000) : 1)
  ) gen_1khz (
      .clk (CLOCK_50),
      .run (SW == 2'b10),  // Reset unless selected
      .tick(tick_1khz)
  );

  // --- Tick Rate Multiplexer ---
  // Select the active tick source for the HMS counter
  always_comb begin
    case (SW)
      2'b00:   hms_enable = tick_1hz;
      2'b01:   hms_enable = tick_25hz;
      2'b10:   hms_enable = tick_1khz;
      2'b11:   hms_enable = 1'b1;
      default: hms_enable = tick_1hz;
    endcase
  end

  // --- HMS Counter ---
  // Tracks hours, minutes, and seconds
  hms_counter hms_inst (
      .clk(CLOCK_50),
      .enable(hms_enable),
      .hours(hours),
      .minutes(minutes),
      .seconds(seconds)
  );

  // --- Binary to BCD Conversion ---
  // Splits binary values into decimal digits for display
  binary_to_bcd bcd_hours (
      .bin ({2'b0, hours}),
      .tens(h_tens),
      .ones(h_ones)
  );
  binary_to_bcd bcd_minutes (
      .bin ({1'b0, minutes}),
      .tens(m_tens),
      .ones(m_ones)
  );
  binary_to_bcd bcd_seconds (
      .bin ({1'b0, seconds}),
      .tens(s_tens),
      .ones(s_ones)
  );

  // --- Seven-Segment Decoders ---
  // Converts BCD digits to active-low segment patterns
  seven_segment hex5_dec (
      .digit(h_tens),
      .blank(1'b0),
      .segments(HEX5)
  );
  seven_segment hex4_dec (
      .digit(h_ones),
      .blank(1'b0),
      .segments(HEX4)
  );
  seven_segment hex3_dec (
      .digit(m_tens),
      .blank(1'b0),
      .segments(HEX3)
  );
  seven_segment hex2_dec (
      .digit(m_ones),
      .blank(1'b0),
      .segments(HEX2)
  );
  seven_segment hex1_dec (
      .digit(s_tens),
      .blank(1'b0),
      .segments(HEX1)
  );
  seven_segment hex0_dec (
      .digit(s_ones),
      .blank(1'b0),
      .segments(HEX0)
  );
endmodule
