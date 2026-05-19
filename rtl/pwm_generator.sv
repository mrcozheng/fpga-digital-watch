`timescale 1ns / 1ps
module pwm_generator #(
    // Number of clock cycles in one PWM period
    parameter int PERIOD_CYCLES = 50_000_000,
    // Number of clock cycles output is high
    parameter int WIDTH = 26,
    parameter int DUTY_CYCLES = 25_000_000
) (
    input  logic clk,
    input  logic rst,
    output logic pwm_out
);


  logic [WIDTH-1:0] count;

  // Instantiate the counter to track the period
  mod_n_counter #(
      .N(PERIOD_CYCLES),
      .WIDTH(WIDTH)
  ) period_counter (
      .clk(clk),
      .rst(rst),
      .enable(1'b1),  // PWM runs continuously
      .count(count)
  );

  // Moore Output Logic:
  // Output is high for count values: 0, 1, 2, ..., (DUTY_CYCLES - 1)
  // This covers exactly DUTY_CYCLES clock cycles.
  always_comb begin
    if (count < WIDTH'(DUTY_CYCLES)) begin
      pwm_out = 1'b1;
    end else begin
      pwm_out = 1'b0;
    end
  end


endmodule
