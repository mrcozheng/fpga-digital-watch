`timescale 1ns / 1ps
module restartable_rate_generator #(
    parameter int CYCLE_COUNT = 2
) (
    input  logic clk,
    input  logic run,
    output logic tick
);
  // Calculate width required for the CYCLE_COUNT [cite: 8]
  localparam int WIDTH = (CYCLE_COUNT > 1) ? $clog2(CYCLE_COUNT) : 1;

  logic [WIDTH-1:0] count;
  logic running_q;

  // Instantiate the mod_n_counter to handle the counting logic
  // We use !run as the synchronous reset to clear the count when not running [cite: 11]
  mod_n_counter #(
      .N(CYCLE_COUNT),
      .WIDTH(WIDTH)
  ) counter_inst (
      .clk   (clk),
      .rst   (!run),  // Synchronous reset when run is low
      .enable(run),   // Only increment when run is high
      .count (count)  // Current count value
  );

  // Moore Output Logic
  // We must register the 'run' signal to ensure the 'tick' output
  // remains a pure Moore output (depends only on registers)[cite: 9, 15].
  always_ff @(posedge clk) begin
    running_q <= run;
  end

  always_comb begin
    if (CYCLE_COUNT == 1) begin
      // For N=1, tick follows the delayed running state [cite: 16]
      tick = running_q;
    end else begin
      // For N > 1, tick is high only at the terminal count AND if running [cite: 17]
      tick = running_q && (count == WIDTH'(CYCLE_COUNT - 1));
    end
  end

endmodule
