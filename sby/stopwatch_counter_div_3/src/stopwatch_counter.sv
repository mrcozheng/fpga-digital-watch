`timescale 1ns / 1ps

module stopwatch_counter #(
    parameter int CYCLES_PER_SECOND = 50_000_000
) (
    input logic clk,
    input logic rst,  // Takes priority over enable
    input logic enable,
    output logic [6:0] minutes,
    output logic [5:0] seconds,
    output logic [6:0] centiseconds
);

  // Calculate the number of clock cycles required for exactly 1 centisecond
  logic tick;
  // logic run_timebase;

  // The rate generator should only run when enabled and not under reset
  // assign run_timebase = enable && !rst;

  // Generate a 1-clock-cycle tick every centisecond
  restartable_rate_generator #(
      .CYCLE_COUNT(CYCLES_PER_SECOND / 100)
  ) rate_gen (
      .clk (clk),
      .run (enable && !rst),
      .tick(tick)
  );

  // Chain the three modulo counters together for mm:ss:cc
  cascade_counter #(
      .N2(100),
      .W2(7),  // Stage 2 (minutes): 0-99 wrap
      .N1(60),
      .W1(6),  // Stage 1 (seconds): 0-59 wrap
      .N0(100),
      .W0(7)  // Stage 0 (centiseconds): 0-99 wrap
  ) counters (
      .clk(clk),
      .rst(rst),
      .enable(tick && enable && !rst),  // Advance counters only when the rate generator ticks
      .count2(minutes),
      .count1(seconds),
      .count0(centiseconds)
  );

endmodule
