`timescale 1ns/1ps
`include "POSIT_CONSTANT.vh"

module posit_top #(
    parameter N  = 8,
    parameter ES = 2,
    parameter MANT_WIDTH = 4
)(
    input  [N-1:0] posit_valA_i,
    input  [N-1:0] posit_valB_i,
    output signed [31:0] p_val_o,
    output signed [5:0] scale_valA,
    output [N-5:0] mantissaA,
    output signed [5:0] scale_valB,
    output [N-5:0] mantissaB
);

wire zero_flagA_w;
wire nar_flagA_w;

wire zero_flagB_w;
wire nar_flagB_w;

wire sign_bitA;

wire sign_bitB;

wire sign_bit_mul;
wire signed [8:0] scale_val_mul;
wire [N-5:0] mantissa_mul;

wire signed [5:0] regime_a_w;
wire        [1:0] exponent_a_w;

wire signed [5:0] regime_b_w;
wire        [1:0] exponent_b_w;

// ----- Exception Detector and Decoder------
exception_detector#(
    .N(N),
    .ES(ES)
) expection_detector_iA(
    .posit_val_i(posit_valA_i),
    .sign_bit_o(sign_bitA),
    .scale_val_o(scale_valA),
    .regime_o(regime_a_w),
    .exponent_o(exponent_a_w),
    .mantissa_o(mantissaA),
    .zero_flag_o(zero_flagA_w),
    .nar_flag_o(nar_flagA_w)
);

exception_detector#(
    .N(N),
    .ES(ES)
) expection_detector_iB(
    .posit_val_i(posit_valB_i),
    .sign_bit_o(sign_bitB),
    .scale_val_o(scale_valB),
    .regime_o(regime_b_w),
    .exponent_o(exponent_b_w),
    .mantissa_o(mantissaB),
    .zero_flag_o(zero_flagB_w),
    .nar_flag_o(nar_flagB_w)
);

// ---------------- Multiplier ----------------
posit_multiplier#(
    .N(N),
    .ES(ES),
    .MANT_WIDTH(MANT_WIDTH)
)posit_multiplier_i(
    .sign_bit_a_i(sign_bitA),
    .sign_bit_b_i(sign_bitB),
    .scale_val_a_i(scale_valA),
    .scale_val_b_i(scale_valB),
    .regime_a_i(regime_a_w),
    .exponent_a_i(exponent_a_w),
    .regime_b_i(regime_b_w),
    .exponent_b_i(exponent_b_w),
    .mantissa_a_i(mantissaA),
    .mantissa_b_i(mantissaB),
    .sign_bit_o(sign_bit_mul),
    .scale_val_o(scale_val_mul),
    .mantissa_o(mantissa_mul)
);

// ---------------- Scaler ----------------
posit_scaler #(
    .N(N),
    .ES(ES)
) posit_scaler_i (
    .sign_bit_i  (sign_bit_mul),
    .scale_val_i (scale_val_mul),
    .mantissa_i  (mantissa_mul),
    .zero_flag_i (zero_flagA_w || zero_flagB_w),
    .nar_flag_i  (nar_flagA_w || nar_flagB_w),
    .p_val_o     (p_val_o)
);

endmodule
