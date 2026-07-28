`timescale 1ns/1ps

module tb_posit_decoder;

parameter N  = 8;
parameter ES = 2;

reg  [N-1:0] posit_val_i;

wire                 sign_bit_o;
wire signed [5:0]    regime_o;
wire [ES-1:0]        exponent_o;
wire [N-5:0]         mantissa_o;

// DUT
posit_decoder #(
    .N(N),
    .ES(ES)
) dut (
    .posit_val_i(posit_val_i),
    .sign_bit_o(sign_bit_o),
    .regime_o(regime_o),
    .exponent_o(exponent_o),
    .mantissa_o(mantissa_o)
);

initial begin

    // Test Case 1: +1 (Posit = 0x40)
    posit_val_i = 8'b0100_0000;
    #10;
    $display("Test Case 1");
    $display("Posit     = %b", posit_val_i);
    $display("Sign      = %0d", sign_bit_o);
    $display("Regime(k) = %0d", regime_o);
    $display("Exponent  = %0d", exponent_o);
    $display("Mantissa  = %b\n", mantissa_o);

    // Test Case 2: +2 (Posit = 0x50)
    posit_val_i = 8'b0101_0000;
    #10;
    $display("Test Case 2");
    $display("Posit     = %b", posit_val_i);
    $display("Sign      = %0d", sign_bit_o);
    $display("Regime(k) = %0d", regime_o);
    $display("Exponent  = %0d", exponent_o);
    $display("Mantissa  = %b\n", mantissa_o);

    $finish;
end

endmodule