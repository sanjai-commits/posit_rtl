`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_top #(
    parameter N  = 8,
    parameter ES = 2
)(
    input  [N-1:0] posit_val_i,
    output signed [31:0] p_val_o
);

wire sign_bit;
wire signed [5:0] scale_val;
wire [N-5:0] mantissa;

// ---------------- Decoder ----------------
posit_decoder #(
    .N(N),
    .ES(ES)
) u_decoder (
    .posit_val_i (posit_val_i),
    .sign_bit_o  (sign_bit),
    .scale_val_o (scale_val),
    .mantissa_o  (mantissa)
);

// ---------------- Scaler ----------------
posit_scaler #(
    .N(N),
    .ES(ES)
) u_scaler (
    .sign_bit_i  (sign_bit),
    .scale_val_i (scale_val),
    .mantissa_i  (mantissa),
    .p_val_o     (p_val_o)
);

endmodule