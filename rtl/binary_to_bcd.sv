
`timescale 1ns / 1ps
module binary_to_bcd (
    input  logic [6:0] bin,   // binary input , 0 -99
    output logic [3:0] tens,  // decimal tens digit ( BCD)
    output logic [3:0] ones   // decimal ones digit ( BCD)
);

  always_comb begin
    // The tens digit is the quotient of dividing by 10
    tens = 4'(bin / 7'd10);

    // The ones digit is the remainder of dividing by 10
    ones = 4'(bin % 7'd10);
  end

endmodule
