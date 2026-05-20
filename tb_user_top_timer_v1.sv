`timescale 1ns / 1ps

module tb_user_top_timer_v1;

  // Scale down time for fast simulation: 1 second = 100 clock cycles
  localparam int SIMCPS = 100;
  localparam time CLKPERIOD = 10ns;

  // DUT Signals
  logic clk = 0;
  logic [3:0] button = 0;
  logic [9:0] sw = 0;

  logic [9:0] led;
  logic [6:0] hours_disp, minutes_disp, seconds_disp;
  logic blank_hours, blank_minutes, blank_seconds;

  // Instantiate the Device Under Test (DUT)
  user_top_timer_v1 #(
      .CYCLES_PER_SECOND(SIMCPS)
  ) dut (
      .clk(clk),
      .button(button),
      .sw(sw),
      .led(led),
      .hours_disp(hours_disp),
      .minutes_disp(minutes_disp),
      .seconds_disp(seconds_disp),
      .blank_hours(blank_hours),
      .blank_minutes(blank_minutes),
      .blank_seconds(blank_seconds)
  );

  // -----------------------------------------------------
  // Clock Generation
  // -----------------------------------------------------
  always #(CLKPERIOD / 2) clk = ~clk;

  // -----------------------------------------------------
  // Helper Task: Simulate a button press
  // -----------------------------------------------------
  task press_btn(input int btn_idx, input int hold_cycles);
    button[btn_idx] = 1'b1;
    repeat (hold_cycles) @(posedge clk);
    button[btn_idx] = 1'b0;
    // Wait a few cycles for internal logic to settle after release
    repeat (5) @(posedge clk);
  endtask

  // -----------------------------------------------------
  // Main Test Sequence
  // -----------------------------------------------------
  initial begin
    $timeformat(-9, 0, " ns", 10);
    $display("--- Starting Timer SV Testbench ---");

    // Wait for reset/initialization
    repeat (5) @(posedge clk);

    // =======================================================
    // PHASE 1: STOPPED MODE (Empty)
    // =======================================================
    $display("[%t] Attempting to start empty timer (Should fail)", $time);
    press_btn(0, 2);  // Short tap Start/Stop
    repeat (SIMCPS) @(posedge clk);
    // Timer should still be 00:00:00

    // =======================================================
    // PHASE 2: SET MODE ENTRY & AUTO-REPEAT
    // =======================================================
    $display("[%t] Holding BTN[3] for >1s to enter Set Mode", $time);
    press_btn(3, SIMCPS + 10);  // Hold for 1.1 simulated seconds

    $display("[%t] Tap BTN[1] (Inc) once on Seconds", $time);
    press_btn(1, 2);  // Seconds should = 1

    $display("[%t] Holding BTN[1] (Inc) to test 10Hz Auto-Repeat", $time);
    // Hold for 1 full second:
    // - First 0.5s (50 cycles): Waiting for threshold
    // - Next 0.5s (50 cycles): Pulses at 10Hz (every 10 cycles) = 5 pulses
    // Total expected increments: 1 (initial) + 5 (repeat) = 6. 
    // Seconds should jump from 1 -> 7.
    press_btn(1, SIMCPS);

    // =======================================================
    // PHASE 3: CYCLING FIELDS
    // =======================================================
    $display("[%t] Tap BTN[3] to move to Minutes", $time);
    press_btn(3, 2);

    $display("[%t] Tap BTN[0] (Dec) once on Minutes (Should wrap 0 -> 59)", $time);
    press_btn(0, 2);

    $display("[%t] Tap BTN[3] to move to Hours", $time);
    press_btn(3, 2);

    $display("[%t] Tap BTN[1] (Inc) once on Hours", $time);
    press_btn(1, 2);  // Hours should = 1

    // =======================================================
    // PHASE 4: EXITING & RUNNING
    // =======================================================
    $display("[%t] Tap BTN[3] to exit Set Mode", $time);
    press_btn(3, 2);  // Timer is now set to 01:59:07 and is STOPPED

    $display("[%t] Tap BTN[0] to start the Countdown", $time);
    press_btn(0, 2);

    // Let it tick down for 2.5 seconds to observe countdown and borrows
    $display("[%t] Running for 2.5 seconds...", $time);
    repeat ((SIMCPS * 2) + (SIMCPS / 2)) @(posedge clk);

    $display("[%t] Tap BTN[0] to pause the timer", $time);
    press_btn(0, 2);

    repeat (SIMCPS) @(posedge clk);  // Ensure it doesn't tick while paused

    $display("--- Testbench Complete ---");

    $finish;
  end

endmodule
