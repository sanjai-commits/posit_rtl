`timescale 1ns/1ps

module posit_decoder_tb;

parameter N  = 8;
parameter ES = 2;

// ---------- DUT inputs ----------
reg  [N-1:0] posit_val;

// ---------- DUT outputs ----------
wire                sign_bit;
wire signed [5:0]   scale_val;
wire signed [5:0]   regime;
wire signed [1:0]   exponent;
wire        [N-5:0] mantissa;

// ---------- Instantiate DUT -------
posit_decoder #(
    .N(N),
    .ES(ES)
) dut (
    .posit_val_i(posit_val),
    .sign_bit_o(sign_bit),
    .scale_val_o(scale_val),
    .regime_o(regime),
    .exponent_o(exponent),
    .mantissa_o(mantissa)
);

// ---------- Test Procedure ----------
initial begin
    $display("Time\tPosit\tScale\tFraction");
    posit_val = 8'b00010010;

    #10;
    $display("Simulation Finished");
    $finish;
end

endmodule